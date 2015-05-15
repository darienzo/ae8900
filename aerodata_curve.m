%% F16 properties during subsonic flight
% Based on equations and data from [3]
function [C_A,C_SF,C_N,C_L,C_M,C_SM] = aerodata(alpha,phi,rho,mu,V,p,q,r)
global c l

%%
% Values of alpha, beta, and delta_h for which the data tables are
% defined.
Re_list = [375 750 1500 3000 6000];
Re_list_short = [375 750 1500 3000];

Re = rho*V*c/mu;
Re_short = Re;
% if Re < Re_list(1)
%     Re = Re_list(1);
%     Re_short = Re_list(1);
% elseif Re > Re_list(end)
%     Re = Re_list(end);
% end
% if Re_short > Re_list_short(end)
%     Re_short = Re_list_short(end);
% end
if V == 0
    V = 0.001;
end

%%
% Interpolate within the tables to find the value for each force and moment
% coefficient that corresponds to the input conditions.
    % Get coefficient components
    Ca = 1636.4*exp(-1.2515/Re) - 1636.4;
    Cn = 16911*exp(1.0088/Re) - 16907;
    Cn1 = 2.3885*exp(138.7553/Re) - 1.6596;
    Cnr = -4.0471*exp(99.7255/Re) + 3.6854;
    Csf1 = 2.3885*exp(138.7553/Re) - 1.6596;
    Cl = (8.9964e-9)*Re + (8.3333e-8);
    Clp = 0.1056*exp(-0.4015/Re) - 0.1056;
    Clphi = -447.8853*Re + 3333.3;
    Csm1 = (1.3333e-5)*Re + (1.9717-14);
    Csm2 = 7.2642*exp(-1.2278/Re) - 7.2792;
    Cm = (3.3287e-6)*Re + (2.0833e-5);
    Cmq = -4.0471*exp(99.7255/Re) + 3.6854;
    Cm0 = 11.3249*exp(-2.4855/Re) - 11.3933;
    Cm1 = (1.3333e-5)*Re - (2.6818e-14);
    
    % Define trig functions
    c_a = cos(alpha);
    s_a = sin(alpha);
    s_2a = sin(2*alpha);
    c_2p = cos(2*phi);
    s_2p = sin(2*phi);
    
%% Compute force coefficients
	% axial-force coefficient (x)
    C_A = Ca*c_a;
    % side-force coefficient(y)
    C_SF = Csf1*s_a*c_2p;
    % normal-force coefficient(-z)
    C_N = Cn*s_a + Cn1*s_a*s_2p + r*l/(2*V)*Cnr;
	% Rolling-moment coefficient
    C_L = Cl*c_a + Clphi*s_a*s_2p + p*l/(2*V)*Clp;
    % Pitching-moment coefficient
    C_M = Cm*c_a + Cm1*s_a*c_2p + q*l/(2*V)*Cmq*s_a*s_a;
    % Yawing-moment coefficient
    C_SM = Csm1*s_2a*s_2p + Csm2*s_a*c_2p;
end