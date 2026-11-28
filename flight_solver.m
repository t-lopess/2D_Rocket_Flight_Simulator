% Core 3-DOF physics engine evaluating state derivatives [x; y; vx; vy] for ode45.
% Computes variable mass dynamics, thrust, gravity, centrifugal relief, drag, and lift.

function dYdt = flight_solver(t, Y, Stage, calc_density, calc_pressure, calc_gravity)

%on ode45 it does not know what h and v are, so to write equations easier we rename them
x = Y(1); 
y = Y(2);
vx = Y(3);
vy = Y(4);


t_local = t - Stage.StartTime;

% A stage with BurnTime = 0 (parachutes) is never "burning"
burning = Stage.BurnTime > 0 && t_local <= Stage.BurnTime;

%environment
R_earth = 6371008.4;            % keep: still needed for the centrifugal term
g       = calc_gravity(y);
density = calc_density(y);
P_atm   = calc_pressure(y);


%mass change, based on the stage and time

if burning
    current_mass = Stage.TotalMass - (Stage.MassFlowRate * t_local);
else
    current_mass = Stage.TotalMass - Stage.MassFlowRate * Stage.BurnTime;
end

%thrust change, based on the stage

if burning
    current_thrust = Stage.ThrustVac - (Stage.ThrustVac - Stage.Thrust_sl) * (P_atm / 101325);
else
    current_thrust = 0;  %engine cutoff
end

%module of speed, using Pythagorean theorem
v = sqrt(vx^2 + vy^2);

%Aerodynamic drag
if burning
    %Engine is firing: sleek aerodynamic profile
    drag = 0.5 * density * v^2 * Stage.Cd * Stage.Area;
    lift = 0; %Sleek rockets ascending symmetrically generate negligible body lift
else
    %Engine is off: blunt-body aero-braking profile
    %Parachutes inflate gradually: area grows linearly over InflationTime
    inflation = 1;
    if isfield(Stage, 'InflationTime') && Stage.InflationTime > 0
        inflation = min(1, t_local / Stage.InflationTime);
    end
    effective_area = Stage.CoastArea * inflation;

    drag = 0.5 * density * v^2 * Stage.CoastCd * effective_area;
    lift = 0.5 * density * v^2 * Stage.CoastCl * effective_area;
end

%to tell where the rocket is moving
flight_angle = atan2(vy, vx);

%to tell where the engine is pointing

if burning
    %The engine smoothly tilts from StartPitch to the target pitch
    current_pitch_deg = Stage.StartPitch - ((Stage.StartPitch - Stage.Pitch) * (t_local / Stage.BurnTime));
    pitch_angle = deg2rad(current_pitch_deg); 
else
    %During coast phases, the rocket just points where it is flying
    pitch_angle = flight_angle; 
end


%acceleration

%Centrifugal force pushes UP against gravity as horizontal speed increases
full_centrifugal_accel = (vx^2) / (R_earth + Y(2));

centrifugal_accel = min(full_centrifugal_accel, g);


ax = (current_thrust*cos(pitch_angle) - drag*cos(flight_angle) - lift*sin(flight_angle)) / current_mass;

ay = ((current_thrust*sin(pitch_angle) - drag*sin(flight_angle) + lift*cos(flight_angle)) / current_mass) - g + centrifugal_accel;


%function output
dYdt = [vx; vy; ax; ay];

end