%% Plot function for Linear Aircraft Simulator
function nonlin_plot(states, input_signal)
% This is the script to plot the output from the linear simulation

close all;

% Plot disturbance input values
figure()
hold on
plot(input_signal,'LineWidth',2);
hold off
grid on
title('input signal and control surfaces (deg)')
legend('elevator command input','aileron command input','rudder command input', ...
    'elevator deflection','aileron deflection','rudder deflection')
xlabel('time (s)')
ylabel('input')

% Plot state data
t = states.Time;
x = states.Data;

figure()
subplot(1,2,1), plot3(x(:,7),x(:,8),x(:,9),'LineWidth',2)
grid on
xlabel('x')
ylabel('y')
zlabel('z')
subplot(1,2,2), plot(t,x(:,7),'LineWidth',2), grid on
hold on
plot(t,x(:,8),'r','LineWidth',2)
plot(t,x(:,9),'g','LineWidth',2)
xlim([0 t(end)])
legend('north (m)','east (m)','altitude (m)')
xlabel('time (s)')
ylabel('position (m)')
hold off

figure()
subplot(2,3,1), plot(t,x(:,7),'LineWidth',2), grid on
xlabel('time (s)')
ylabel('x_i_n_e_r_t_i_a_l (north - m)')
subplot(2,3,2), plot(t,x(:,8),'LineWidth',2), grid on
xlabel('time (s)')
ylabel('y_i_n_e_r_t_i_a_l (east - m)')
subplot(2,3,3), plot(t,x(:,9),'LineWidth',2), grid on
xlabel('time (s)')
ylabel('z_i_n_e_r_t_i_a_l (altitude - m)')
subplot(2,3,4), plot(t,x(:,10)*180/pi,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('phi (deg)')
subplot(2,3,5), plot(t,x(:,11)*180/pi,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('theta (deg)')
subplot(2,3,6), plot(t,x(:,12)*180/pi,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('psi (deg)')

figure()
Vt = sqrt(x(:,1).^2+x(:,2).^2+x(:,3));
subplot(1,3,1), plot(t,Vt,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('velocity (m/s)')
subplot(1,3,2), plot(t,atan2(x(:,3),x(:,1))*180/pi,'LineWidth',2)
grid on
xlabel('time (s)')
ylabel('angle of attack (deg)')
subplot(1,3,3), plot(t,asin(x(:,2)./Vt)*180/pi,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('side slip (deg)')

figure()
subplot(2,3,1), plot(t,x(:,1),'LineWidth',2), grid on
xlabel('time (s)')
ylabel('u (m/s)')
subplot(2,3,2), plot(t,x(:,2),'LineWidth',2), grid on
xlabel('time (s)')
ylabel('v (m/s)')
subplot(2,3,3), plot(t,x(:,3),'LineWidth',2), grid on
xlabel('time (s)')
ylabel('w (m/s)')
subplot(2,3,4), plot(t,x(:,4)*180/pi,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('roll rate (deg/s)')
subplot(2,3,5), plot(t,x(:,5)*180/pi,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('pitch rate (deg/s)')
subplot(2,3,6), plot(t,x(:,6)*180/pi,'LineWidth',2), grid on
xlabel('time (s)')
ylabel('yaw rate (deg/s)')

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