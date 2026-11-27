function [value, isterminal, direction] = ground_event(~, Y)

    value = Y(2) - 0;   %Monitor the altitude
    isterminal = 1;     %1 = Abort the simulation when triggered
    direction = -1;     %-1 = Only trigger when the value is dropping (falling)
end

%this function checks if the altitude has reached 0ft, falling, 
%to stop the simulation (the function does not stop it).