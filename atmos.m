%% Find Atmospheric Properties
% Get the air density, air pressure, tempurature, and speed of sound based
% on the input altitude.  Based on US 1976 standard atmosphere.
function [rho,pres,temp,c,mu] = atmos(h)
global m2mm

h = h/m2mm;
R = 6371000;        % Earth radius, m
% convert h from geometric altitude to geopotential altitude
h = R*h/(R + h);

altitude = [-1000 0 1000 2000 3000 4000 5000 6000 7000 8000 9000 10000 ...
    15000 20000 25000 30000 40000 50000 60000 70000 80000];
if h < altitude(1)
    h = altitude(1);
elseif h > altitude(end)
    h = altitude(end);
end

density = [1.347 1.225 1.112 1.007 0.9093 0.8194 0.7364 0.6601 0.59 ...
    0.5258 0.4671 0.4135 0.1948 0.08891 0.04008 0.01841 0.003996 ...
    0.001027 0.0003097 0.00008283 0.00001846];
pressure = [113900 101325 89880 79500 70120 61660 54050 47220 41110 ...
    35650  30800 26500 12110 5529 2549 1197 287 79.78 21.96 5.2 1.1];
temperature = [294.65 288.15 281.65 275.15 268.66 262.17 255.68 249.19 ...
    242.7 236.21 229.73 223.25 216.65 216.65 221.55 226.51 250.35 ...
    248.15 247.02 219.58 198.64];
viscosity = [1.821 1.789 1.758 1.726 1.694 1.661 1.628 1.595 1.561 ...
    1.527 1.493 1.458 1.422 1.422 1.448 1.475 1.601 1.704 1.584 1.438 1.321];

%%
% Interpolate to get values
pres = interp1(altitude,pressure,h)/m2mm^2; % pressure, N/m^2
temp = interp1(altitude,temperature,h);     % temperature, K
rho = interp1(altitude,density,h)/m2mm^3;   % density, kg/m^3
c = 331.3 + 0.606*(temp-273.15)*m2mm;       % speed of sound, m/s
mu = interp1(altitude,viscosity,h)*10^-5/m2mm;   % viscosity, Ns/m^2

if isnan(pres)||isnan(temp)||isnan(rho)||isnan(c)||isnan(mu)
    keyboard
end