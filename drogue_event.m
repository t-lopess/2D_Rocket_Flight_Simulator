function [value, isterminal, direction] = drogue_event(~, Y)

value = Y(2) - 7620; %25000 ft
isterminal = 1;
direction = -1;
end

%this function checks if the altitude has reached 25000ft, falling, 
%to deploy the drogue parachutes.