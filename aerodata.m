%% F16 properties during subsonic flight
% Based on equations and data from [3]
function [C_A,C_SF,C_N,C_L,C_M,C_SM] = aerodata(alpha,phi,rho,mu,V,p,q,r)
global c l deg2rad
%%
% Values of alpha, beta, and delta_h for which the data tables are
% defined.
Re_list = [375 750 1500 3000 6000];
Re_list_short = [375 750 1500 3000];

Re = rho*V*c/mu;
Re_short = Re;
if Re < Re_list(1)
    Re = Re_list(1);
    Re_short = Re_list(1);
elseif Re > Re_list(end)
    Re = Re_list(end);
end
if Re_short > Re_list_short(end)
    Re_short = Re_list_short(end);
end
if V == 0
    V = 0.001;
end

%%
% Interpolate within the tables to find the value for each force and moment
% coefficient that corresponds to the input conditions.
Ca = interp1(Re_list,get_Ca_data(),Re,'linear','extrap');
Cn = interp1(Re_list,get_Cn_data(),Re,'linear','extrap');
Cn1 = interp1(Re_list,get_Cn1_data(),Re,'linear','extrap');
Cnr = interp1(Re_list,get_Cnr_data(),Re,'linear','extrap');
Csf1 = interp1(Re_list,get_Csf1_data(),Re,'linear','extrap');
% Cl = interp1(Re_list,get_Cl_data(),Re,'linear','extrap');
Clph1 = interp1(Re_list,get_Clphi_data(),Re,'linear','extrap');
Clp = interp1(Re_list,get_Clp_data(),Re,'linear','extrap');
Cm = interp1(Re_list,get_Cm_data(),Re,'linear','extrap');
Cm1 = interp1(Re_list_short,get_Cm1_data(),Re_short,'linear','extrap');
% Cmq = interp2(Re_list,alpha_list,get_Cmq_data(),Re,alpha);
Cmq = interp1(Re_list,get_Cmq_data(),Re,'linear','extrap');
Csm1 = interp1(Re_list,get_Csm1_data(),Re,'linear','extrap');
Csm2 = interp1(Re_list,get_Csm2_data(),Re,'linear','extrap');
k0 = interp1(Re_list,get_k0_data(),Re);
k1 = interp1(Re_list,get_k1_data(),Re);
k2 = interp1(Re_list,get_k2_data(),Re);
K0 = interp1(Re_list,get_K0_data(),Re);
K1 = interp1(Re_list,get_K1_data(),Re);
K3 = interp1(Re_list,get_K3_data(),Re);
K4 = interp1(Re_list,get_K4_data(),Re);
K7 = interp1(Re_list,get_K7_data(),Re);
K8 = interp1(Re_list,get_K8_data(),Re);
K2 = 0;

%%
% Calculate the force and moment coefficients
Sbar = log(16/Re) - 0.5772;

% axial-force coefficient (x)
% C_A = -k0*cos(alpha);
C_A = Ca*cos(alpha);

% normal-force coefficient(-z)
% C_N = (16*pi/Re)*(2*Sbar-1)/(4*Sbar^2)*sin(alpha) + ...
%     (16*pi/Re)*1/(4*Sbar^2)*sin(alpha)*cos(2*phi);
% C_N = k1*sin(alpha) + k2*sin(alpha)*cos(2*phi);
C_N = Cn*sin(alpha) + Cn1*sin(alpha)*sin(2*phi);

% side-force coefficient(y)
% if phi<45*deg2rad
%     C_SF = (C_N*(18*pi/Re)*1/(4*Sbar^2)*sin(2*phi))/((16*pi/Re)*(2*Sbar-1)/(4*Sbar^2)+(16*pi/Re)*1/(4*Sbar^2)*cos(2*phi));
% else
%     C_SF = 0.25;
% end
% C_SF = k2*sin(alpha)*sin(2*phi);
C_SF = Csf1*sin(alpha)*cos(2*phi);

% Rolling-moment coefficient
% C_L = Cl*cos(alpha) + Clph1*sin(alpha)*sin(2*phi) + p*l/(2*V)*Clp;
% C_L = K3*sin(alpha)*sin(2*phi);
C_L = Clph1*sin(alpha)*sin(2*phi) + p*l/(2*V)*Clp;

% Pitching-moment coefficient
% C_M = K0*sin(2*alpha) + K3*sin(2*alpha)*cos(2*phi);
C_M = Cm*cos(alpha) + Cm1*sin(alpha)*cos(2*phi) + q*l/(2*V)*Cmq*sin(alpha)^2;

% Yawing-moment coefficient
% C_SM = K2*sin(2*alpha)*sin(2*phi);
C_SM = Csm1*sin(2*alpha)*sin(2*phi) + Csm2*sin(alpha)*cos(2*phi) + r*l/(2*V)*Cnr;

if isnan(C_A)||isnan(C_N)||isnan(C_SF)||isnan(C_L)||isnan(C_M)||isnan(C_SM)
    keyboard
end
end

%%
% Data from Table 4

%%%%%%%%%%%%%%%%%%%%%%%%%%
% CA-related data tables %
%%%%%%%%%%%%%%%%%%%%%%%%%%
function Ca_data = get_Ca_data()
% data for alpha=0, varies in Re
Ca_data = -1*[5.5 2.6 1.3 0.7 0.4];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%
% CN-related data tables %
%%%%%%%%%%%%%%%%%%%%%%%%%%
function Cn_data = get_Cn_data()
% data for alpha=pi/2, varies in Re
Cn_data = [49.0 28.0 16.5 10.0 5.5];
end

function Cn1_data = get_Cn1_data()
% data for alpha=pi/2, varies in Re
Cn1_data = [1.8 1.2 1.0 0.8 0.8];
end

function Cnr_data = get_Cnr_data()
% varies in Re, constant in alpha
Cnr_data = [-1.6 -0.9 -0.7 -0.5 -0.4];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CSF-related data tables %
%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Csf1_data = get_Csf1_data()
% data for alpha=pi/2, varies in Re
Csf1_data = [1.8 1.2 1 0.8 0.8];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%
% CL-related data tables %
%%%%%%%%%%%%%%%%%%%%%%%%%%
function Cl_data = get_Cl_data()
% data for alpha=0, varies in Re
Cl_data = [0.3 0.7 1.4 2.7 5.4]*10^(5);
end

function Clp_data = get_Clp_data()
% varies in Re, constant in alpha
Clp_data = [-1.13e-4 -5.65e-5 -2.82e-5 -1.41e-5 -0.71e-5];
end

function Clphi_data = get_Clphi_data()
% data for alpha=pi/2, varies in Re
Clphi_data = [-1.7 -3.4 -6.8 -13 -27]*10^(-5);
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%
% CSM-related data tables %
%%%%%%%%%%%%%%%%%%%%%%%%%%%
function Csm1_data = get_Csm1_data()
% data for alpha=pi/4, varies in Re
Csm1_data = [0.005 0.01 0.02 0.04 0.08];
end

function Csm2_data = get_Csm2_data()
% data for alpha=pi/2, varies in Re
Csm2_data = [-0.039 -0.026 -0.022 -0.017 -0.017];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%
% CM-related data tables %
%%%%%%%%%%%%%%%%%%%%%%%%%%
function Cm_data = get_Cm_data()
% data for alpha=pi/4, varies in Re
Cm_data = [0.0013 0.0025 0.005 0.01 0.02];
end

function Cmq_data = get_Cmq_data()
% data for alpha=pi/2, varies in Re
Cmq_data = [-1.6 -0.9 -0.7 -0.5 -0.4];
end

function Cm0_data = get_Cm0_data()
% data for alpha=0, varies in Re
Cm0_data = [-0.144 -0.102 -0.092 -0.078 -0.071];
end

function Cm1_data = get_Cm1_data()
% data for alpha=pi/4, varies in Re
Cm1_data = [0.005 0.01 0.02 0.04];
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% k-coefficient data tables %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function k0_data = get_k0_data()
k0_data = [5.5 2.6 1.3 0.7 0.4];
end

function k1_data = get_k1_data()
k1_data = [7.9 4.4 3.0 2.2 1.7];
end

function k2_data = get_k2_data()
k2_data = [1.8 1.2 1.0 0.8 0.8];
end

function K0_data = get_K0_data()
K0_data = [0.0013 0.0025 0.0050 0.0100 0.0200];
end

function K1_data = get_K1_data()
K1_data = [0.005 0.01 0.02 0.04 0.08];
end

function K3_data = get_K3_data()
K3_data = [-1.7 -3.4 -6.7 -13.5 -27.0]*10^(-5);
end

function K4_data = get_K4_data()
K4_data = [-0.144 -0.102 -0.092 -0.078 -0.071];
end

function K7_data = get_K7_data()
K7_data = [-0.039 -0.026 -0.022 -0.017 -0.017];
end

function K8_data = get_K8_data()
K8_data = [0.3 0.7 1.4 2.7 5.4]*10^(-5);
end