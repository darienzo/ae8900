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
%   theta0 - pitch angle at the root of the blade               %
%   twist - blade twist (deg)                                   %
%                                                               %
% Outputs:                                                      %
%   CT - coefficient of thrust                                  %
%   CP - coefficient of power                                   %
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function [nondimL,az,radii] = blade_lift2()
M = 10;     N = 10;
theta0 = 0.2286;
twist = -0.3142;

r0 = 0;             % let rotor root be at the center of the disk
R = 8.18;           % rotor radius (m)
sigma = 0.0826;     % solidity
omega = 27.02;      % rotation rate (rad/s)
% CTsigma = 2.23;     % blade loading (CT/sigma)
CTsigma = 0.12;     % blade loading (CT/sigma)
CT = CTsigma*sigma  % coefficient of thrust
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
tol = 1e-6;         % set tolerance for iterations

% loop over azimuthal segments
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
        while abs(alpha_tpp - alpha_tpp_0) > tol    % iterate until convergence
            alpha_tpp_0 = alpha_tpp;
            alpha_tpp = atan2(mu^2*fA,2*CT*cos(alpha_tpp_0));
        end
        alpha_deg = alpha_tpp*180/pi
        
        % find lambda_tpp using iteration
        lambda_tpp_0 = sqrt(CT/2);  % initial previous value to enter loop with
                                    % based on rotor in hover
        lambda_tpp = mu*tan(alpha_tpp) + CT/(2*sqrt(mu^2 + lambda_tpp_0^2));
                                    % initial guess of lambda_tpp based on
                                    % lambda_tpp_0
        while abs(lambda_tpp - lambda_tpp_0) > tol  % iterate until convergence
            lambda_tpp_0 = lambda_tpp;
            lambda_c = mu*tan(alpha_tpp);
            lambda_i_glauert = CT/(2*sqrt(mu^2 + lambda_tpp_0^2));
            lambda_tpp = lambda_c + lambda_i_glauert;
            
            % modify induced inflow from assignment
            lambda_i = lambda_i_glauert*(1 + ...
                ((4/3*mu/lambda_tpp)/(1.2 + mu/lambda_tpp))*r/R*cos(psi));
            lambda_tpp = lambda_c + lambda_i;
        end
        lambda_tpp;
        
        % find the flapping angles
        theta1s = 0;            % initial guess for theta1s
        beta0_0 = 0;            % initial previous value to enter loop with
        beta0 = gamma*(theta0/8*(1 + mu^2) + twist/10*(1 + 5/6*mu^2) + ...
            mu/6*theta1s - lambda_tpp/6);       % initial guess for beta0
                                                % based on theta1s
        while abs(beta0_0 - beta0) > tol        % iterate until convergence
            beta0_0 = beta0;
            theta1c = -(-4/3*mu*beta0)/(1 + 1/2*mu^2);
            theta1s = (-8/3*mu*(theta0 - 3/4*lambda_tpp + 3/4*mu*theta1s + ...
                3/4*twist))/(1 - 1/2*mu^2);
            beta0 = gamma*(theta0/8*(1 + mu^2) + twist/10*(1 + 5/6*mu^2) + ...
                mu/6*theta1s - lambda_tpp/6);
        end
        beta0;
        
        % find theta and beta
        theta = theta0 + twist*r/R + theta1c*cos(psi) + theta1s*sin(psi);
        beta = beta0;
        
        % solve for UT_omegaR and UP_omegaR
        UT_omegaR = r/R + mu*sin(psi);
        UP_omegaR = lambda_tpp + mu/cos(alpha_tpp)*cos(psi)*sin(beta);

        % find nondimensional lift, L'/(rho*a*c*(omega*R)^2)
        nondimL(i,j) = 1/2*UT_omegaR*(UT_omegaR*theta - UP_omegaR);
            Mp_seg(i,j) = r/R*cos(psi)*nondimL(i,j)*dr;
            Mr_seg(i,j) = r/R*sin(psi)*nondimL(i,j)*dr;
        T_seg(i,j) = nondimL(i,j)*dr;
    end
end

theta1s_deg = theta1s*180/pi;
theta1c_deg = theta1c*180/pi;
theta0_deg = theta0*180/pi;
M_pitch = sigma*a/(2*pi*R^2)*(sum(sum(Mp_seg)*dpsi));
M_roll = sigma*a/(2*pi*R^2)*(sum(sum(Mr_seg)*dpsi));
CT = sigma*a/(2*pi*R)*sum(sum(T_seg)*dpsi);
end