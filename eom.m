%% Aircraft equations of motion
% Determine derivative of state variables based on aircraft flight
% dynamics
function x_dot = eom(t,x)
%%
% Based on Robert Stengel's Flight Dynamics:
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
%
% Output:
%  Time derivative of state vector x
%
% Calls:
%  atmos.m
%  dcm.m

% Print current time
t

% Declare global variables
global g m Ixx Iyy Izz Ixy Ixz Iyz c l S use_flowfield ...
    Re_data t_data force_data lvar Fx Fy Fz alt0 vel_data

% Set chaff property values
g = 9.8;            % gravitational acceleration, m/s^2
m = 2.4494e-7;      % mass, kg (5.40e-7 lb)
Ixx = 2.5761e-16;   % roll moment of inertia, kg*m^2 (19.0e-17 slug*ft^2)
Iyy = 4.1759e-11;   % pitch moment of inertia, kg*m^2 (3.08e-11 slug*ft^2)
Izz = Iyy;          % yaw moment of inertia, kg*m^2
Ixz = 0.0;          % product moment of inertia, kg*m^2
Ixy = 0.0;          % product moment of inertia, kg*m^2
Iyz = 0.0;          % product moment of inertia, kg*m^2
c = 0.0001524;      % reference width, m (0.006 in)
l = 0.045212 + lvar;       % reference length, m (1.78 in)
S = c*l;            % reference area, m^2

%%
% Get atmospheric data
HIB = dcm(x(10),x(11),x(12));
[rho,pres,temp,a,mu] = atmos(x(9));

% Get flowfield
if use_flowfield
    loc = [x(7),x(8),x(9)];
    
    % Check if within bounds, otherwise move to be so
    if loc(1)<20
        loc(1) = 20;
    elseif loc(1)>150
        loc(1) = 150;
    end
    if loc(2)<-60
        loc(2) = -60;
    elseif loc(2)>250
        loc(2) = 250;
    end
    if loc(3)<0
        loc(3) = 0;
    elseif loc(3)>alt0+85
        loc(3) = alt0+85;
    end
    
    ux_a = Fx(loc(1),loc(2),loc(3));
    uy_a = Fy(loc(1),loc(2),loc(3));
    uz_a = Fz(loc(1),loc(2),loc(3));

    % Ensure retrieved velocities are valid
    if isnan(ux_a)||isnan(uy_a)||isnan(uz_a)
        keyboard
    end
    
   % Create disturbance vector
    wind = HIB'*[ux_a; uy_a; uz_a];
    u_a = wind(1);	v_a = wind(2);	w_a = wind(3);
else
   % No flow
    wind = HIB'*[0;0;0];
    u_a = wind(1);	v_a = wind(2);	w_a = wind(3);
end

%%
% Find forces acting on aircraft
u = x(1)-u_a;   v = x(2)-v_a;   w = x(3)-w_a;
p = x(4);       q = x(5);       r = x(6);
V = sqrt(u^2 + v^2 + w^2);
alpha = atan2(sqrt(v^2+w^2),u);
% tilt = atan2(u*w,v*V);
% tilt = atan2(v,V);
tilt = atan2(v,u);
xi = atan2(w,v);
if isnan(tilt)
    tilt = 0;
end
qbar = 0.5*rho*V^2;
qbarS = qbar*S;
Re = rho*V*c/mu;
Re_data(end+1) = Re;
t_data(end+1) = t;

[Ca,Csf,Cn,Cma,Cmn,Cmsf] = aerodata(alpha,tilt,rho,Re,V, ...
    x(4),x(5),x(6));

Cx = Ca;
Cy = Csf*sin(xi) - Cn*cos(xi);
Cz = -Cn*sin(xi) - Csf*cos(xi);
Cl = Cma;
% Cm = Cmn*sin(xi) - Cmsf*cos(xi);
% Cn = Cmn*cos(xi) + Cmsf*sin(xi);
Cm = Cmn;
Cn = Cmsf;

X = Cx*qbarS;
Y = Cy*qbarS;
Z = Cz*qbarS;
L =	Cl*qbarS*l;
M =	Cm*qbarS*c;
N =	Cn*qbarS*l;
force_data(end+1,:) = [X,Y,Z,L,M,N];

%%
% Determine the time derivatives of the state variables
% Based on equations 3.6-19 to 3.6-39 from Stengel

u_d = X/m - g*sin(x(11)) + x(6)*v - x(5)*w;
v_d = Y/m + g*sin(x(10))*cos(x(11)) - x(6)*u + x(4)*w;
w_d = Z/m + g*cos(x(10))*cos(x(11)) + x(5)*u - x(4)*v;
% u_d = X/m - g*sin(x(11)) + x(6)*x(2) - x(5)*x(3);
% v_d = Y/m + g*sin(x(10))*cos(x(11)) - x(6)*x(1) + x(4)*x(3);
% w_d = Z/m + g*cos(x(10))*cos(x(11)) + x(5)*x(1) - x(4)*x(2);

% u_d = X/m - g*sin(x(11)) + x(6)*x(2) - x(5)*x(3);
% v_d = Y/m - x(6)*x(1) + x(4)*x(3);
% w_d = Z/m + g*cos(x(11)) + x(5)*x(1) - x(4)*x(2);
% u_d = X/m - g*sin(x(11));
% v_d = Y/m;
% w_d = Z/m + g*cos(x(11));

p_d = (Izz*L + Ixz*N - (Izz*(Izz - Iyy) + Ixz*Ixz)*x(5)*x(6) + ...
    Ixz*(Ixx-Iyy+Izz)*x(4)*x(5))/(Ixx*Izz - Ixz*Ixz);
q_d = (M + (Izz-Ixx)*x(4)*x(6) - Ixz*(x(4)*x(4)-x(6)*x(6)))/Iyy;
r_d = (Ixx*N + Ixz*L + (Ixx*(Ixx-Iyy)+Ixz*Ixz)*x(4)*x(5) - ...
    Ixz*(Ixx-Iyy+Izz)*x(5)*x(6))/(Ixx*Izz - Ixz*Ixz);
% p_d = L/Ixx;
% q_d = M/Iyy - p*r*Ixx/Iyy - r^2*tan(x(11));
% r_d = N/Izz + p*q*Ixx/Izz + r*q*tan(x(11));

y = HIB * [x(1);x(2);x(3)];
x_d = y(1);
y_d = y(2);
z_d = y(3);
vel_data(end+1,:) = [x_d;y_d;z_d];

phi_d = x(4) + (x(5)*sin(x(10)) + x(6)*cos(x(10)))*tan(x(11));
theta_d = x(5)*cos(x(10)) - x(6)*sin(x(10));
psi_d = (x(5)*sin(x(10)) + x(6)*cos(x(10)))/cos(x(11));

%%
% Build state derivative vector
x_dot = [u_d; v_d; w_d; p_d; q_d; r_d; x_d; y_d; z_d; phi_d; theta_d; psi_d];