%% Main function for Chaff Simulator
function main()
close all;
clear all;
clc;

global rad2deg deg2rad data use_flowfield Re_data t_data force_data lvar ...
    Fx Fy Fz alt0 vel_data

PLOT = 1;           % plot output immediately after computing
RANDOM_IC = 1;      % randomize initial conditions
use_flowfield = 1;  % use input flow field (provide location in addr if true)
addr = 'E:/Projects/chaff/chaffsim/flowfields/c_130';
flowfile = strcat(addr,filesep,'flowfield.mat');

vel0 = 30;          % initial velocity
alt0 = 5000;        % initial altitude
loc0 = [105.3 16 alt0+44.6];    % wing release point
% loc0 = [92.6 29.5 alt0+44];    % tail release point
N = 10;             % number of chaff particles
tend = 1.5;           % simulation end time

seed = 123;         % random seed
rng(seed);          % initialize random number generator

% Check if using flow field data; if so, load the field
if use_flowfield
    if ~exist(flowfile)
        data = flowfield2(addr);
    else
        load(flowfile);
    end
else
    data = 0;
end

% Angle conversions
rad2deg = 180/pi;
deg2rad = pi/180;

wb = waitbar(0,'Processing');   % open waitbar
tot_start = tic;    % start timer

%% Loop over each piece of chaff
for n=1:N
    % Find initial conditions
    if RANDOM_IC
        alpha0 = (15*randn(1)+0)*deg2rad
        phi0 = (15*randn(1)+15)*deg2rad
        psi0 = (15*randn(1)+315)*deg2rad
        HIB = dcm(phi0,alpha0,psi0);
        xdot0 = (5*randn(1)+vel0)*cos(pi/4);
        ydot0 = (5*randn(1)+vel0)*sin(pi/4);
        zdot0 = 0;
        uvw = HIB'*[xdot0; ydot0; zdot0;];
        u0 = uvw(1);    v0 = uvw(2);    w0 = uvw(3);
        lvar = 0.0005*randn(1);
    else
        alpha0 = 0*deg2rad;
        phi0 = 15*deg2rad;
        psi0 = 315*deg2rad;
        HIB = dcm(phi0,alpha0,psi0);
        xdot0 = (vel0)*cos(pi/4);
        ydot0 = (vel0)*sin(pi/4);
        zdot0 = 0;
        uvw = HIB'*[xdot0; ydot0; zdot0;];
        u0 = uvw(1);    v0 = uvw(2);    w0 = uvw(3);
        lvar = 0;
    end
    
    % Update waitbar
    set(get(findobj(wb,'type','axes'),'title'), 'string', ...
        sprintf('Processing - phi0: %f alpha0: %f psi0: %f u0: %f v0: %f w0: %f', ...
        phi0*rad2deg,alpha0*rad2deg,psi0*rad2deg,u0,v0,w0));
    waitbar((n-1)/N);
    
    % Set initial rotation rates to 0
    p = 0*deg2rad;  q = 0*deg2rad;  r = 0*deg2rad;
    
    % State initial conditions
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
    
    t0 = 0;     % initial time
    
    % Simulation
    tstart = tic;
    
    % ode45
    tspan = [t0:0.001:tend];
    opts = odeset('Events',@ode_events,'InitialStep',1e-5, ...
        'RelTol',1e-4,'AbsTol',1e-6);
    [t,x_tmp,te,xe] = ode15s(@eom,tspan,x0,opts);
    x(n,:,:) = x_tmp;
    
    toc(tstart) % stop timer for individual chaff piece
end
waitbar(n/N,'Processing');  % update waitbar
toc(tot_start)  % stop timer for all chaff particles
close(wb);      % close waitbar

%% Plot
if PLOT
    % Plot 3d trajectories
    figure()
    hold on
    plot3(x(:,:,7)',x(:,:,8)',x(:,:,9)','LineWidth',2)
    grid on
    xlabel('x','FontSize',12,'FontWeight','bold')
    ylabel('y','FontSize',12,'FontWeight','bold')
    zlabel('z','FontSize',12,'FontWeight','bold')
    hold off

    % Plot inertial positions and angles
    figure()
    hold on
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
    hold off

    % Plot overall velocity and angles of attack and sideslip
    figure()
    hold on
    for i=1:N
        Vt(i,:) = sqrt(x(i,:,1).^2+x(i,:,2).^2+x(i,:,3).^2);
    end
    subplot(1,3,1), plot(t,Vt(:,:),'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('velocity (m/s)')
        xlim([0 tend])
    subplot(1,3,2), plot(t,atan2(sqrt(x(:,:,2).^2+x(:,:,3).^2),...
        x(:,:,1))*rad2deg,'LineWidth',2), grid on
        grid on
        xlabel('time (s)')
        ylabel('angle of attack (deg)')
        xlim([0 tend])
    subplot(1,3,3), plot(t,atan2(x(:,:,2),x(:,:,1))*rad2deg,'LineWidth',2), grid on
        xlabel('time (s)')
        ylabel('sideslip angle (deg)')
        xlim([0 tend])
    hold off
    
    % Plot body velocities and rotation rates
    figure()
    hold on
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
    
    % Set label properties
    set(findall(gcf,'type','text'),'FontSize',12,'FontWeight','bold')
end

%% Get cloud size in each dimension, and final velocity
x_width = max(x(:,end,7))-min(x(:,end,7));
y_width = max(x(:,end,8))-min(x(:,end,8));
z_width = max(x(:,end,9))-min(x(:,end,9));
ave_width = mean([x_width,y_width,z_width]);
% ave_vel = mean(Vi(:,end))

% print to file
% fid = fopen('outputs.txt');
% fprintf(fid,[str(x_width) str(y_width) str(z_width) str(ave_width) str(ave_vel)]);
% fclose(fid);

%% Save data to base workspace
assignin('base','t',t);
assignin('base','x',x);
%assignin('base','widths',[x_width,y_width,z_width,ave_width])