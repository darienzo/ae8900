function plotCm(x,trim_hist,t)
alphas = x(:,14);
betas = x(:,15);
dh = trim_hist(1,end);
da = trim_hist(2,end);
dr = trim_hist(3,end);
dsb = trim_hist(4,end);
dlef = trim_hist(5,end);
p = x(:,4);
q = x(:,5);
r = x(:,6);
V = x(:,13);
% function plotCm(alphas,trim_hist)
% global g m Ixx Iyy Izz Ixy Ixz Iyz b S cbar xcg xcgref hE

g = 9.8;            % gravitational acceleration, m/s^2
m = 9295.44;        % mass, kg
Ixx = 12874.8;      % roll moment of inertia, kg*m^2
Iyy = 75673.6;      % pitch moment of inertia, kg*m^2
Izz = 85552.1;      % yaw moment of inertia, kg*m^2
Ixz = 1331.4;       % product moment of inertia, kg*m^2
Ixy = 0.0;          % product moment of inertia, kg*m^2
Iyz = 0.0;          % product moment of inertia, kg*m^2
b = 9.144;          % reference wing span, m
S = 27.87;          % reference wing area, m^2
cbar = 3.45;        % mean aerodynamic chord, m
xcg = 0.3;          % c.g. location, fraction of cbar
xcgref = 0.35;      % reference c.g. location, fraction of cbar
hE = 216.9;         % engine angular momentum, kg*m^2/s

% alphas = alphas*pi/180;
% betas = zeros(1,length(alphas));
% dh = trim_hist(1,end);
% da = trim_hist(2,end);
% dr = trim_hist(3,end);
% dsb = trim_hist(4,end);
% dlef = trim_hist(5,end);
% p = zeros(1,length(alphas));
% q = zeros(1,length(alphas));
% r = zeros(1,length(alphas));
% V = 250*ones(1,length(alphas));

Cm = zeros(1,length(alphas));
for i=1:length(alphas)
    [Cxt,Cyt,Czt,Clt,Cmt,Cnt] = aerodata(alphas(i)*180/pi, ...
        betas(i)*180/pi,dh*180/pi,da*180/pi,dr*180/pi, ...
        dsb*180/pi,dlef*180/pi,p(i),q(i),r(i),V(i));
    Cm(i) = Cmt;
end

% figure(1)
% plot(t,alphas*180/pi)
% grid on
% xlabel('t')
% ylabel('\alpha')

figure(2)
plot(alphas*180/pi,Cm)
grid on
xlabel('angle of attack')
ylabel('Cm')
end