%% Find the body-to-earth rotation matrix
% Use Euler angles to find the directional cosine matrix needed to convert
% from the body-fixed coordinate system to the earth-fixed one.
% Based on equations from [1], modified to account for +z points up instead
% of down.
function H = dcm(phi,theta,psi)
%%
% Compute commonly used trig functions.
cos_psi = cos(psi);         sin_psi = sin(psi);
cos_theta = cos(theta);     sin_theta = sin(theta);
cos_phi = cos(phi);         sin_phi = sin(phi);

%%
% Find rotation about yaw, pitch, and roll axis, respectively.
H_psi = [cos_psi -sin_psi 0; sin_psi cos_psi 0; 0 0 1];
H_theta = [cos_theta 0 sin_theta; 0 1 0; sin_theta 0 -cos_theta];
H_phi = [1 0 0; 0 cos_phi -sin_phi; 0 sin_phi cos_phi];

%%
% Combine to form rotation matrix.
H = H_psi * H_theta * H_phi;
% H = inv([cos_psi*cos_theta sin_psi*cos_theta -sin_theta; ...
%     -sin_psi cos_theta 0; ...
%     cos_psi*sin_theta sin_psi*sin_theta cos_theta]);