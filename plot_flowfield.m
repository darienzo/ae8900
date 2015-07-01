global Fx Fy Fz

addr = 'E:\Documents\GradSchool\summer_15\chaffsim\flowfields\heli_test';
flowfile = strcat(addr,filesep,'flowfield.mat');
if use_flowfield
    if ~exist(flowfile)
        data = flowfield2(addr,alt0);
    else
        load(flowfile);
    end
else
    data = 0;
end

[Xq,Yq,Zq] = meshgrid(-2.5:0.125:2.5);
Uq = Fx(Xq,Yq,Zq);
Vq = Fy(Xq,Yq,Zq);
Wq = Fz(Xq,Yq,Zq);
quiver3(Xq,Yq,Zq,Uq,Vq,Wq);
xlabel('X','fontweight','b'), ylabel('Y','fontweight','b'), zlabel('Z','fontweight','b');
title('Linear Interpolation Method','fontweight','b');