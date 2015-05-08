%% Main function for Aircraft Simulator
function main()
% This is the script to run the simulation
%
% References:
%   [1] Stengel, Robert F., <i>Flight Dynamics.</i> Princeton University
%       Press, Princeton, NJ, 2004.
%   [2] Sonneveldt, Lars. "Nonlinear F-16 Model Description," Faculty of
%       Aerospce Engineering, Delft University of Technology, 2006.
%   [3] Nguyen, L. T., Ogburn, M. E., Gilbert, W. P., Kibler, K. S., Brown,
%       P. W., and Deal, P., "Simulator Study of Stall/Post-Stall
%       Characteristics of a Fighter Airplane with Relaxed Longitudinal Static
%       Stability," NASA TP-1538, Dec. 1979.
%   [4] Aerodynamic data from [3] was typed in the input files from 
%       http://www.aem.umn.edu/people/faculty/balas/darpa_sec/SEC.Software.html#F16Manual
%   [5] Fox, M. C., and Forrest, D. K., "Supersonic Aerodynamic
%       Characteristics of an Advanced F-16 Derivative Aircraft Configuration,"
%       NASA TP-3355, Jun. 1993.

% set(findall(0,'type','figure'), 'HandleVisibility', 'off');
close all;
% clear all;
clc;

global x m2mm rad2deg

ANIMATE = 0;
PLOT = 1;
m2mm = 10^0;        % convert meters to millimeters
rad2deg = 180/pi;
vel0 = 10*m2mm;
alt0 = 1000*m2mm;
tend = 0.1;
seed = 123;
rng(seed);

alpha0 = pi/2*rand(1)
phi0 = pi/2*rand(1)
psi0 = pi/2*rand(1)
v0 = rand(1);
w0 = rand(1);

% Set rotation rates to optimize to (rad/s)
p = 0;  q = 0;  r = 0;

%% State initial conditions
x0(1) = vel0;
x0(2) = v0;
x0(3) = w0;
x0(4) = p;
x0(5) = q;
x0(6) = r;
x0(7) = 0;
x0(8) = 0;
x0(9) = alt0;
x0(10) = 0;
x0(11) = alpha0;
x0(12) = 0;
x0(13) = sqrt(x0(1)^2+x0(2)^2+x0(3)^2);     %V
x0(14) = x0(11);                            %alpha
x0(15) = 0;                                 %tilt angle

x = x0;

x0 = [x(13)*cos(alpha0) x(2) x(13)*sin(alpha0) x(4) x(5) x(6) x(7) x(8) ...
    x(9) x(10) alpha0 x(12) x(13) alpha0 x(15)];

t0 = 0;

%% Simulation
tstart = tic;
% tend = 200;                               % Provided in input gui
tspan = [t0:0.0001:tend];
opts = odeset('Events',@ode_events);
[t,x,te,xe] = ode45(@eom,tspan,x0,opts);

% tspan = [t0:0.00001:tend];
% [t,x] = rk4(@eom,t0,tend,x0,length(tspan));
% x = x';

toc(tstart)

%% Plot
if PLOT
    figure()
    subplot(1,2,1), plot3(x(:,7)/m2mm,x(:,8)/m2mm,x(:,9)/m2mm,'LineWidth',2)
        grid on
        xlabel('x')
        ylabel('y')
        zlabel('z')
    subplot(1,2,2), plot(t,x(:,7),'LineWidth',2), grid on
        hold on
        plot(t,x(:,8),'r','LineWidth',2)
        plot(t,x(:,9),'g','LineWidth',2)
        xlim([0 tend])
        legend('north (m)','east (m)','altitude (m)')
        xlabel('time (s)')
        ylabel('position (m)')
        hold off

    figure()
    subplot(2,3,1), plot(t,x(:,7)/m2mm,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('x_i_n_e_r_t_i_a_l (north - m)')
    subplot(2,3,2), plot(t,x(:,8)/m2mm,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('y_i_n_e_r_t_i_a_l (east - m)')
    subplot(2,3,3), plot(t,x(:,9)/m2mm,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('z_i_n_e_r_t_i_a_l (altitude - m)')
    subplot(2,3,4), plot(t,x(:,10)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('phi (deg)')
    subplot(2,3,5), plot(t,x(:,11)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('theta (deg)')
    subplot(2,3,6), plot(t,x(:,12)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('psi (deg)')

    figure()
    Vt = sqrt(x(:,1).^2+x(:,2).^2+x(:,3).^2)/m2mm;
    subplot(1,3,1), plot(t,Vt,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('velocity (m/s)')
    subplot(1,3,2), plot(t,atan2(x(:,3),x(:,1))*180/pi,'LineWidth',2)
        grid on
        xlabel('time (s)')
        ylabel('angle of attack (deg)')
    subplot(1,3,3), plot(t,x(:,15)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('tilt angle (deg)')
        
    figure()
    subplot(2,3,1), plot(t,x(:,1)/m2mm,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('u (m/s)')
    subplot(2,3,2), plot(t,x(:,2)/m2mm,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('v (m/s)')
    subplot(2,3,3), plot(t,x(:,3)/m2mm,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('w (m/s)')
    subplot(2,3,4), plot(t,x(:,4)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('roll rate (deg/s)')
    subplot(2,3,5), plot(t,x(:,5)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('pitch rate (deg/s)')
    subplot(2,3,6), plot(t,x(:,6)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('yaw rate (deg/s)')
        
    set(findall(gcf,'type','text'),'FontSize',10)
end

%% Animate
if ANIMATE
    % Check for Aerospace Toolbox
    if cellfun(@(f) license('test',f),{'Aerospace_Toolbox'})
        h = Aero.Animation;
        h.FramesPerSecond = 10;
        h.TimeScaling = 1;
        idx = h.createBody('falcon.ac','Ac3d');
        simdata = [t,x(:,7),x(:,8),x(:,9),x(:,10),x(:,11),x(:,12)];
        h.Bodies{1}.TimeSeriesSource = simdata;
        h.Camera.PositionFcn = @staticCameraPosition;
        h.show();
%         h.VideoRecord = 'on';
%         h.VideoQuality = 50;
%         h.VideoCompression = 'Motion JPEG AVI';
%         h.VideoFilename = 'aerosim_animation';
        h.play();
%         h.VideoRecord = 'off';
    else
        warning(strcat('Aerospace Toolbox license missing.  It is', ...
            ' required to view animation.'));
    end
end

%% Save data to base workspace
assignin('base','t',t);
assignin('base','x',x);