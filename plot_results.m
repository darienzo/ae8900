tend = 1.5;
N = 9;
rad2deg = 180/pi;
deg2rad = pi/180;
vel = [0 150 0];
plot_rel_vel = 1;

% Plot 3d trajectories
figure()
hold on
plot3(x(:,:,7)',x(:,:,8)',x(:,:,9)','LineWidth',2)
grid on
xlabel('x','FontSize',12,'FontWeight','bold')
ylabel('y','FontSize',12,'FontWeight','bold')
zlabel('z','FontSize',12,'FontWeight','bold')
hold off

% Plot inertial displacements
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

% Plot velocities
figure()
hold on
for i=1:N
    Vt(i,:) = sqrt(x(i,:,1).^2+x(i,:,2).^2+x(i,:,3).^2);
end
plot(t,Vt(:,:),'LineWidth',2)
grid on
xlabel('time (s)')
ylabel('relative velocity (m/s)')
xlim([0 tend])
hold off
set(findall(gcf,'type','text'),'FontSize',12,'FontWeight','bold')
if plot_rel_vel
    for i=1:N
        for j=1:length(x(1,:,1))
            HIB = dcm(x(i,j,10),x(i,j,11),x(i,j,12));
            Vi_comp(i,j,:) = HIB*[x(i,j,1);x(i,j,2);x(i,j,3)];
            Vi(i,j) = sqrt((Vi_comp(i,j,1)-vel(1))^2 + (Vi_comp(i,j,2)-vel(2))^2 + ...
                (Vi_comp(i,j,3)-vel(3))^2);
        end
    end
end
figure()
hold on
plot(t,Vi(:,:),'LineWidth',2)
grid on
xlabel('time (s)')
ylabel('inertial velocity (m/s)')
xlim([0 tend])
hold off
set(findall(gcf,'type','text'),'FontSize',12,'FontWeight','bold')
    
% Plot rates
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

set(findall(gcf,'type','text'),'FontSize',12,'FontWeight','bold')

%% Get cloud size in each dimension, and final velocity
x_width = max(x(:,end,7))-min(x(:,end,7))
y_width = max(x(:,end,8))-min(x(:,end,8))
z_width = max(x(:,end,9))-min(x(:,end,9))
ave_width = mean([x_width,y_width,z_width])
ave_vel = mean(Vi(:,end))