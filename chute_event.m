function [value, isterminal, direction] = chute_event(~, Y)

    value = Y(2) - 2895; %9500 ft
    isterminal = 1;
    direction = -1;
end

%this function checks if the altitude has reached 9500ft, falling, 
%to deploy the main parachutes.