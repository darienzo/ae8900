% Elizabeth Benitez
% AE6070 Pset 3
% Determine Nondimension Lift

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% blade_lift                                                    %
%                                                               %
% Use Blade Element-Momentum Theory to determine and assuming   %
% forward flight, compute the nondimension lift along the blade %
% as it rotates.                                                %
%                                                               %
% Inputs:                                                       %
%   N - number of blade segments                                %
%   M - number of azimuthal segments                            %
%   theta0 - pitch angle at the root of the blade               %
%   twist - blade twist (deg)                                   %
%                                                               %
% Outputs:                                                      %
%   CT - coefficient of thrust                                  %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [nondimL,az,radii,theta0,CT] = blade_lift()
global r0 R CT_goal fA gamma mu a M N twist dr dpsi sigma  ...
    beta0_compute CT_compute nondimL_compute az_compute radii_compute ...
    Mp_compute Mr_compute

% data based on paper "Rotor Performance of a UH-60 Rotor System"
% and a "mathmatical model of uh-60"

M = 100;     N = 100;
theta0 = 0;
twist = -0.3142;

r0 = 0;             % let rotor root be at the center of the disk
R = 8.18;           % rotor radius (m)
sigma = 0.0826;     % solidity
omega = 27.02;      % rotation rate (rad/s)
CTsigma = 1;     % blade loading (CT/sigma)
CT_goal = CTsigma*sigma % coefficient of thrust
fA = 0.015;         % fuselage flat plate area (f=0.015*A)
gamma = 8.1936;     % lock number (rho*Cl_alpha*c*R^4/I_b)
mu = 40/(omega*R);  % advance ratio (V*cos(alpha)/(omega*R))
a = 5.73;           % coefficient of lift slope
dr = R/N;
dpsi = 2*pi/M;

% initialize arrays and variables
radii = zeros(1,N+1);
az = zeros(1,N+1);
nondimL = zeros(N+1,N+1);
Mp_seg = zeros(N+1,N+1);
Mr_seg = zeros(N+1,N+1);
M_pitch = 10;
M_roll = 10;
tol = 1e-6;         % set tolerance for iterations

% thetas = [17 -5.8258 2.2056];       % hw 3 values
thetas = [10.871 -7.339 0];       % hw 3 values

% uncomment below to run trimmed
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% options = optimoptions('fsolve','TolFun',1e-10,'TolX',1e-10);
% [thetas,fval,exitflag] = fsolve(@moments,thetas*pi/180,options)
% thetas = thetas*180/pi
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% uncomment below to run untrimmed
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
moments(thetas*pi/180)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

CT = CT_compute;
nondimL = nondimL_compute;
az = az_compute;
radii = radii_compute;
end

function output = moments(thetas)
global r0 R CT_goal fA gamma mu a M N twist dr dpsi sigma  ...
    beta0_compute CT_compute nondimL_compute az_compute radii_compute ...
    Mp_compute Mr_compute
% initialize arrays and variables
radii = zeros(1,N+1);
az = zeros(1,N+1);
nondimL = zeros(N+1,N+1);
lambdas = zeros(N+1,N+1);
Mp_seg = zeros(N+1,N+1);
Mr_seg = zeros(N+1,N+1);
M_pitch = 10;
M_roll = 10;
tol = 1e-6;         % set tolerance for iterations
CT = CT_goal;

% set theta values
theta0 = thetas(1);
theta1s = thetas(2);
theta1c = thetas(3);

CT_internal_diff = 10;
CT_new = CT;
ct_cnt = 0;
while abs(CT_internal_diff) > tol
    ct_cnt = ct_cnt + 1
    CT = CT_new;
    % iterated process until beta0 = 1/(2*pi*I*omega^2)*int(int(L'rdr)dpsi)
    beta0_new = 10*pi/180;
    beta_diff = 10;
    beta_cnt = 0;
    while abs(beta_diff) > tol
        beta_cnt = beta_cnt + 1
        for j=1:M+1
            psi = 2*pi/M*(j-1);         % angle along the rotation (rad)
            az(j) = psi*180/pi;         % save this angle to an array (deg)

            % loop over each radial blade segment
            for i=1:N+1
                r = (R - r0)/N*(i-1);   % local radius value
                radii(i) = r/R;         % save this dimension to an array

                % find alpha_tpp using iteration
                alpha_tpp_0 = 0;        % initial previous value to enter loop with
                alpha_tpp = atan2(mu^2*fA,2*CT*cos(alpha_tpp_0)); % initial guess of
                                        % alpha_tpp based on alpha_tpp_0
                cnt = 0;
                while abs(alpha_tpp - alpha_tpp_0) > tol    % iterate until convergence
                    cnt = cnt + 1;
                    alpha_tpp_0 = alpha_tpp;
                    alpha_tpp = atan2(mu^2*fA,2*CT*cos(alpha_tpp_0));

                    if cnt > 100
                        error('alpha_tpp will not converge')
                    end
                end
                alpha_deg = alpha_tpp*180/pi;

                % find lambda_tpp using iteration
                lambda_tpp_0 = sqrt(CT/2);  % initial previous value to enter loop with
                                            % based on rotor in hover
                lambda_tpp = mu*tan(alpha_tpp) + CT/(2*sqrt(mu^2 + lambda_tpp_0^2));
                % initial guess of lambda_tpp based on lambda_tpp_0
                cnt = 0;
                while abs(lambda_tpp - lambda_tpp_0) > tol  % iterate until convergence
                    cnt = cnt + 1;
                    lambda_tpp_0 = lambda_tpp;
                    lambda_c = mu*tan(alpha_tpp);
                    lambda_i_glauert = CT/(2*sqrt(mu^2 + lambda_tpp_0^2));
                    lambda_tpp = lambda_c + lambda_i_glauert;

                    % modify induced inflow from assignment
                    lambda_i = lambda_i_glauert*(1 + ...
                        ((4/3*mu/lambda_tpp)/(1.2 + mu/lambda_tpp))*r/R*cos(psi));
                    lambda_tpp = lambda_c + lambda_i;

                    if cnt > 50
                        error('lambda_tpp will not converge')
                    end
                end
                lambdas(i,j) = lambda_tpp;

                % find beta0
                beta0 = beta0_new;

                % find theta and beta
                theta = theta0 + twist*r/R + theta1c*cos(psi) + theta1s*sin(psi);
                beta = beta0;

                % solve for UT_omegaR and UP_omegaR
                UT_omegaR = r/R + mu*sin(psi);
                UP_omegaR = lambda_tpp + mu/cos(alpha_tpp)*cos(psi)*sin(beta);

                % find nondimensional lift, L'/(rho*a*c*(omega*R)^2)
                nondimL(i,j) = 1/2*UT_omegaR*(UT_omegaR*theta - UP_omegaR);

                % find thrust and rolling moment for blade segment
                Mp_seg(i,j) = r*cos(psi)*nondimL(i,j)*dr;
                Mr_seg(i,j) = r*sin(psi)*nondimL(i,j)*dr;

                % save beta0 and T contribution from this slice of blade
                beta_0_seg(i,j) = r*nondimL(i,j)*dr;
                T_seg(i,j) = nondimL(i,j)*dr;
            end
        end

        beta0_new = gamma/(2*pi*R^2)*sum(sum(beta_0_seg)*dpsi);
        beta_diff = beta0_new - beta0
        
        if beta_cnt > 50
            error('beta0 will not converge')
        end
    end
    
    % get coefficient of thrust
    CT_new = sigma*a/(2*pi*R)*sum(sum(T_seg)*dpsi)
    CT_internal_diff = CT_new - CT
    
    if ct_cnt > 50
        error('CT will not converge')
    end
end
CT = CT_new
CT_diff = CT - CT_goal;

alpha_deg = alpha_tpp*180/pi
lambda_tpp

% get total pitching and rolling moments
M_pitch = sigma*a/(2*pi*R^2)*sum(sum(Mp_seg)*dpsi)
M_roll = sigma*a/(2*pi*R^2)*sum(sum(Mr_seg)*dpsi)

beta0_deg = beta0*180/pi
beta0_compute = beta0;
CT_compute = CT;
nondimL_compute = nondimL;
az_compute = az;
radii_compute = radii;
Mp_compute = M_pitch;
Mr_compute = M_roll;

output = [M_pitch,M_roll,CT_diff];
end