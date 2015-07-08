global Fx Fy Fz

addr = 'D:\Documents\grad_school\2nd_Year\Summer_2015\chaffsim\flowfields\forward_flight';
flowfile = strcat(addr,filesep,'flowfield.mat');

if ~exist(flowfile)
    data = flowfield2(addr);
else
    load(flowfile);
end

% [Xq,Yq,Zq] = meshgrid(-35:5:45,-30:5:70,-10:5:60);
[Xq,Yq,Zq] = meshgrid(-15:5:25,-10:5:50,10:5:40);
Uq = Fx(Xq,Yq,Zq);
Vq = Fy(Xq,Yq,Zq);
Wq = Fz(Xq,Yq,Zq);
quiver3(Xq,Yq,Zq,Uq,Vq,Wq);
xlabel('X','fontweight','b'), ylabel('Y','fontweight','b'), zlabel('Z','fontweight','b');
title('Linear Interpolation Method','fontweight','b');