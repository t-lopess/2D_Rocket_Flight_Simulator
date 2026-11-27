%These function calculates an ISA-based atmospheric temperature, pressure, and density model.

function [density, pressure_Pa] = get_isa_density(h)

T_Celsius = zeros(size(h));
P_kPa = zeros(size(h));


tropo = h < 11000;

lower_strat = h >= 11000 & h < 25000;

upper_strat = h >= 25000;

%Troposphere
T_Celsius(tropo) = 15.04 - (0.00649 .* h(tropo));
P_kPa(tropo) = 101.29 .* ((T_Celsius(tropo) + 273.1)./288.08).^5.256;

%Lower Stratosphere
T_Celsius(lower_strat) = -56.46;
P_kPa(lower_strat) = 22.65 .* exp(1.73 - 0.000157 .* h(lower_strat));

%Upper Stratosphere   
T_Celsius(upper_strat) = -131.21 + (0.00299 .* h(upper_strat));
P_kPa(upper_strat) = 2.488 .* ((T_Celsius(upper_strat) + 273.1)./ 216.6).^(-11.388);


P_kPa = max(0, P_kPa); %prevents from negative pressures

%Calculate density

density = P_kPa./(0.2869.*(T_Celsius + 273.1));

density = max(0, density);


%for the flight solver
pressure_Pa = P_kPa * 1000;

vacuum = h >= 85000;
density(vacuum) = 0;
pressure_Pa(vacuum) = 0;

end