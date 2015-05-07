function [value,isterminal,direction]=ode_events(t,x)
global opt_param last_reset RETRIM
if ~isempty(x)
    value = [x(9),round(mod(t(end),1))];
    isterminal = [1,0];
    direction = [-1,0];
    if x(9) <= 0
        disp(strcat('Aircraft crashed (altitude<0) at time',32,num2str(t)));
    end
end