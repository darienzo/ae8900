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

global rad2deg deg2rad data use_flowfield Re_data t_data force_data lvar ...
    Fx Fy Fz alt0 vel_data

ANIMATE = 0;
PLOT = 1;
RANDOM_IC = 1;
use_flowfield = 1;
% addr = 'E:\Documents\grad_school\2nd_Year\Summer_2015\ae8900_cfd\baffle\postProcessing\sets\15';
addr = 'D:\Documents\grad_school\2nd_Year\Summer_2015\chaffsim\flowfields\forward_flight';
% addr = 'E:\Documents\GradSchool\summer_15\chaffsim\flowfields\forward_flight'
vel0 = 30;
alt0 = 40;
% loc0 = [3.5 24 alt0+27.25];     %top
loc0 = [7.5 25 alt0+24];     %side
% loc0 = [0 0 alt0+0];
flowfile = strcat(addr,filesep,'flowfield.mat');
N = 10;
tend = 2;
if use_flowfield
    if ~exist(flowfile)
        data = flowfield2(addr);
    else
%         load(flowfile);
    end
else
    data = 0;
end
rad2deg = 180/pi;
deg2rad = pi/180;

seed = 987;
rng(seed);

wb = waitbar(0,'Processing');
tot_start = tic;
for n=1:N
    if RANDOM_IC
        alpha0 = (15*randn(1))*deg2rad
        phi0 = (15*randn(1)+90)*deg2rad
        psi0 = (15*randn(1)+315)*deg2rad
        HIB = dcm(phi0,alpha0,psi0);
        xdot0 = (5*randn(1)+vel0)*cos(pi/4);
        ydot0 = (5*randn(1)-vel0)*sin(pi/4);
        zdot0 = 0;
        uvw = HIB'*[xdot0; ydot0; zdot0;];
        u0 = uvw(1);    v0 = uvw(2);    w0 = uvw(3);
        lvar = 0.0005*randn(1);
    else
        alpha0 = 0*deg2rad;
        phi0 = 90*deg2rad;
        psi0 = 315*deg2rad;
        HIB = dcm(phi0,alpha0,psi0);
        xdot0 = (vel0)*cos(pi/4);
        ydot0 = (-vel0)*sin(pi/4);
        zdot0 = 0;
        uvw = HIB'*[xdot0; ydot0; zdot0;];
        u0 = uvw(1);    v0 = uvw(2);    w0 = uvw(3);
        lvar = 0;
    end
    set(get(findobj(wb,'type','axes'),'title'), 'string', ...
        sprintf('Processing - phi0: %f alpha0: %f psi0: %f u0: %f v0: %f w0: %f', ...
        phi0*rad2deg,alpha0*rad2deg,psi0*rad2deg,u0,v0,w0));
    waitbar((n-1)/N);
    
    % Set rotation rates to optimize to (rad/s)
    p = 0*deg2rad;  q = 0*deg2rad;  r = 0*deg2rad;
    
    %% State initial conditions
    x0(1) = u0;
    x0(2) = v0;
    x0(3) = w0;
    x0(4) = p;
    x0(5) = q;
    x0(6) = r;
    x0(7) = loc0(1);
    x0(8) = loc0(2);
    x0(9) = loc0(3);
    x0(10) = phi0;
    x0(11) = alpha0;
    x0(12) = psi0;
    % x0(13) = sqrt(x0(1)^2+x0(2)^2+x0(3)^2);     %V
    % x0(14) = x0(11);                            %alpha
    % x0(15) = x0(2)/x0(13);                      %tilt angle
    
    t0 = 0;
    
    %% Simulation
    tstart = tic;
    
    % ode45
    tspan = [t0:0.001:tend];
    opts = odeset('Events',@ode_events,'InitialStep',1e-5,'RelTol',1e-8,'AbsTol',1e-10);
%     [t,x_tmp,te,xe] = ode15s(@eom,tspan,x0,opts);
    [t,x_tmp,te,xe] = ode45(@eom,tspan,x0,opts);
    x(n,:,:) = x_tmp;
    
    % % odehybrid
    % tspan = [t0,tend];
    % [t,x_tmp] = rkadapt(@eom,tspan,x0);
    % x(n,:,:) = x_tmp;
    
    % % rk4
    % tspan = [t0:1e-4:tend];
    % [t,x_tmp] = rk4(@eom,t0,tend,x0,length(tspan));
    % x(n,:,:) = x_tmp';
    
    % % acado
    % settings = ACADOintegratorsSettings;
    % settings.Model = { @eom };        % matlab version
    % % settings.Model = 'eom_cpp';         % cpp version
    % settings.Integrator = 'BDF';
    % settings.Tolerance = 1e-2;
    % settings.MaxNumberOfSteps = 1000000000;
    % settings.MinimumStepSize = 1e-25;
    % settings.InitialStepSize = 1e-3;
    % [ xend, output ] = ACADOintegrators( settings,x0',t0,tend )
    % t = output.xTrajectory(:,1);
    % x(n,:,:) = output.xTrajectory(:,2:end);
    
    toc(tstart)
end
waitbar(n/N,'Processing');
toc(tot_start)
close(wb);

%% Plot
if PLOT
    figure()
    hold on
%     for n=1:N
        plot3(x(:,:,7)',x(:,:,8)',x(:,:,9)','LineWidth',2)
%         subplot(1,2,1), plot3(x(:,:,7)',x(:,:,8)',x(:,:,9)','LineWidth',2)
        grid on
        xlabel('x','FontSize',12,'FontWeight','bold')
        ylabel('y','FontSize',12,'FontWeight','bold')
        zlabel('z','FontSize',12,'FontWeight','bold')
        
%         subplot(1,2,2), plot(t,x(:,:,7),'LineWidth',2), grid on
%         hold on
%         plot(t,x(:,:,8),'r','LineWidth',2)
%         plot(t,x(:,:,9),'g','LineWidth',2)
%         xlim([0 tend])
%         legend('north (m)','east (m)','altitude (m)')
%         xlabel('time (s)')
%         ylabel('position (m)')
%     end
    hold off

    figure()
    hold on
%     for n=1:N
    subplot(2,3,1), plot(t,x(:,:,7),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('x_i_n_e_r_t_i_a_l (north - m)')
        xlim([0 tend])
    subplot(2,3,2), plot(t,x(:,:,8),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('y_i_n_e_r_t_i_a_l (east - m)')
        xlim([0 tend])
    subplot(2,3,3), plot(t,x(:,:,9),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('z_i_n_e_r_t_i_a_l (altitude - m)')
        xlim([0 tend])
    subplot(2,3,4), plot(t,x(:,:,10)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('phi (deg)')
        xlim([0 tend])
    subplot(2,3,5), plot(t,x(:,:,11)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('theta (deg)')
        xlim([0 tend])
    subplot(2,3,6), plot(t,x(:,:,12)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('psi (deg)')
        xlim([0 tend])
    %    end
    hold off

    figure()
    hold on
%     for n=1:N
    for i=1:N
        Vt(i,:) = sqrt(x(i,:,1).^2+x(i,:,2).^2+x(i,:,3).^2);
    end
    subplot(1,3,1), plot(t,Vt(:,:),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('velocity (m/s)')
        xlim([0 tend])
%     subplot(1,3,2), plot(t,atan2(x(:,:,3),x(:,:,1))*rad2deg,'LineWidth',2)
%     subplot(1,3,2), plot(t,x(:,:,14)*rad2deg,'LineWidth',2)
    subplot(1,3,2), plot(t,atan2(sqrt(x(:,:,2).^2+x(:,:,3).^2),...
        x(:,:,1))*rad2deg,'LineWidth',2), grid on
        grid on
        xlabel('time (s)')
        ylabel('angle of attack (deg)')
        xlim([0 tend])
%     subplot(1,3,3), plot(t,x(:,:,15)*rad2deg,'LineWidth',2), grid on
%     subplot(1,3,3), plot(t,atan2(x(:,:,1).*x(:,:,3),x(:,:,2).*Vt)*rad2deg,'LineWidth',2), grid on
%     subplot(1,3,3), plot(t,atan2(x(:,:,2),Vt)*rad2deg,'LineWidth',2), grid on
    subplot(1,3,3), plot(t,atan2(x(:,:,2),x(:,:,1))*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('tilt angle (deg)')
        xlim([0 tend])
%     end
    hold off
    
    figure()
    hold on
%     subplot(2,3,1), plot(t,vel_data(:,1),'LineWidth',2), grid on
%         xlabel('time (s)')
%         ylabel('u (m/s)')
%         xlim([0 tend])
%     subplot(2,3,2), plot(t,vel_data(:,2),'LineWidth',2), grid on
%         xlabel('time (s)')
%         ylabel('v (m/s)')
%         xlim([0 tend])
%     subplot(2,3,3), plot(t,vel_data(:,3),'LineWidth',2), grid on
%         xlabel('time (s)')
%         ylabel('w (m/s)')
%         xlim([0 tend])
    subplot(2,3,1), plot(t,x(:,:,1),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('u (m/s)')
        xlim([0 tend])
    subplot(2,3,2), plot(t,x(:,:,2),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('v (m/s)')
        xlim([0 tend])
    subplot(2,3,3), plot(t,x(:,:,3),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('w (m/s)')
        xlim([0 tend])
    subplot(2,3,4), plot(t,x(:,:,4)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('roll rate (deg/s)')
        xlim([0 tend])
    subplot(2,3,5), plot(t,x(:,:,5)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('pitch rate (deg/s)')
        xlim([0 tend])
    subplot(2,3,6), plot(t,x(:,:,6)*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('yaw rate (deg/s)')
        xlim([0 tend])
    hold off
        
    set(findall(gcf,'type','text'),'FontSize',12,'FontWeight','bold')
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

%% Get cloud size in each dimension
x_width = max(x(:,end,7))-min(x(:,end,7));
y_width = max(x(:,end,8))-min(x(:,end,8));
z_width = max(x(:,end,9))-min(x(:,end,9));
ave_width = mean([x_width,y_width,z_width]);

%% Save data to base workspace
assignin('base','t',t);
assignin('base','x',x);
assignin('base','widths',[x_width,y_width,z_width,ave_width])