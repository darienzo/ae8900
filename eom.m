%% Aircraft equations of motion
% Determine derivative of state variables based on aircraft flight
% dynamics
function x_dot = eom(t,x)
%%
% Based on Robert Stengel's [1] Flight Dynamics slides:
% http://www.princeton.edu/~stengel/MAE331Lecture10.pdf
%
% Input:
%   Time t
%   State vector x:
%       x(1) = u
%       x(2) = v
%       x(3) = w
%       x(4) = p (roll-rate)
%       x(5) = q (pitch-rate)
%       x(6) = r (yaw-rate)
%       x(7) = xi (x in inertial frame)
%       x(8) = yi (y in inertial frame)
%       x(9) = zi (z in inertial frame)
%       x(10) = phi (roll)
%       x(11) = theta (pitch)
%       x(12) = psi (yaw)
%       x(13) = V (total velocity)
%       x(14) = alpha (angle of attack)
%       x(15) = phi (angle of tilt)
%
% Output:
%  Time derivative of state vector x
%
% Calls:
%  atmos.m
%  dcm.m
t

global m2mm g m Ixx Iyy Izz Ixy Ixz Iyz c l S

g = 9.8*m2mm;       % gravitational acceleration, m/s^2
m = 2.4494e-7;      % mass, kg (5.40e-7 lb)
Ixx = 2.5761e-16*m2mm^2;   % roll moment of inertia, kg*m^2 (19.0e-17 slug*ft^2)
Iyy = 4.1759e-11*m2mm^2;   % pitch moment of inertia, kg*m^2 (3.08e-11 slug*ft^2)
Izz = Iyy;          % yaw moment of inertia, kg*m^2
Ixz = 0.0;          % product moment of inertia, kg*m^2
Ixy = 0.0;          % product moment of inertia, kg*m^2
Iyz = 0.0;          % product moment of inertia, kg*m^2
c = 0.0001524*m2mm;      % reference width, m (0.006 in)
l = 0.045212*m2mm;       % reference length, m (1.78 in)
S = c*l;            % reference area, m^2

b=3;
Ixx = Ixx*10^b;
Iyy = Iyy*10^b;
m = m*10^b;
Izz = Iyy;

%%
% Get atmospheric data
[rho,pres,temp,a,mu] = atmos(x(9));

%%
% Find forces acting on aircraft
% Va = [x(1);x(2);x(3)] + wind;
% V = sqrt(Va(1).^2+Va(2).^2+Va(3).^2);

V = x(13);
alpha = x(14);
phi = x(10);
if isnan(phi)
    phi = 0;
end
mach = V/a;
qbar = 0.5*rho*V^2;
qbarS = qbar*S;
Re = rho*V*c/mu;

[Cx,Cy,Cz,Cl,Cm,Cn] = aerodata(alpha,phi,rho,mu,V, ...
    x(4),x(5),x(6));

X = Cx*qbarS;
Y = Cy*qbarS;
Z = Cz*qbarS;
L =	Cl*qbarS*l;
M =	Cm*qbarS*c;
N =	Cn*qbarS*l;

% if abs(t-0.24)<1e-2
%     keyboard
% end
%%
% Determine the time derivatives of the state variables
% Based on equations 3.6-19 to 3.6-39 from Stengel
u_d = X/m - g*sin(x(11)) + x(6)*x(2) - x(5)*x(3);
v_d = Y/m + g*sin(x(10))*cos(x(11)) - x(6)*x(1) + x(4)*x(3);
w_d = Z/m + g*cos(x(10))*cos(x(11)) + x(5)*x(1) - x(4)*x(2);

p_d = (Izz*L + Ixz*N - (Izz*(Izz - Iyy) + Ixz*Ixz)*x(5)*x(6) + ...
    Ixz*(Ixx-Iyy+Izz)*x(4)*x(5))/(Ixx*Izz - Ixz*Ixz);
q_d = (M + (Izz-Ixx)*x(4)*x(6) - Ixz*(x(4)*x(4)-x(6)*x(6)))/Iyy;
r_d = (Ixx*N + Ixz*L + (Ixx*(Ixx-Iyy)+Ixz*Ixz)*x(4)*x(5) - ...
    Ixz*(Ixx-Iyy+Izz)*x(5)*x(6))/(Ixx*Izz - Ixz*Ixz);

HIB = dcm(x(10),x(11),x(12));
y = HIB * [x(1);x(2);x(3)];
x_d = y(1);
y_d = y(2);
z_d = y(3);

phi_d = x(4) + (x(5)*sin(x(10)) + x(6)*cos(x(10)))*tan(x(11));
theta_d = x(5)*cos(x(10)) - x(6)*sin(x(10));
psi_d = (x(5)*sin(x(10)) + x(6)*cos(x(10)))/cos(x(11));

V_d = (x(1)*u_d + x(2)*v_d + x(3)*w_d)/x(13);
alpha_d = (x(1)*w_d - x(3)*u_d)/(x(1)*x(1) + x(3)*x(3));
% phi_d = (v_d*x(13) - x(2)*V_d)/(x(13)*x(13)*cos(x(15)));

%%
% Build state derivative vector
x_dot = [u_d; v_d; w_d; p_d; q_d; r_d; x_d; y_d; z_d; phi_d; theta_d; psi_d;
    V_d; alpha_d; phi_d];
% if isnan(x_dot(13))
%     keyboard;
% end