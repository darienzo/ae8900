close all; clear all; clc;

% Data
Re_list = [375 750 1500 3000 6000];
Re_list_short = [375 750 1500 3000];

Ca_data = -1*[5.5 2.6 1.3 0.7 0.4];
Cn_data = [49.0 28.0 16.5 10.0 5.5];
Cn1_data = [1.8 1.2 1.0 0.8 0.8];
Cnr_data = [-1.6 -0.9 -0.7 -0.5 -0.4];
Csf1_data = [1.8 1.2 1 0.8 0.8];
Cl_data = [0.3 0.7 1.4 2.7 5.4]*10^(-5);
Clp_data = [-1.13e-4 -5.65e-5 -2.82e-5 -1.41e-5 -0.71e-5];
Clphi_data = [-1.7 -3.4 -6.8 -13 -27]*10^5;
Csm1_data = [0.005 0.01 0.02 0.04 0.08];
Csm2_data = [-0.039 -0.026 -0.022 -0.017 -0.017];
Cm_data = [0.0013 0.0025 0.005 0.01 0.02];
Cmq_data = [-1.6 -0.9 -0.7 -0.5 -0.4];
Cm0_data = [-0.144 -0.102 -0.092 -0.078 -0.071];
Cm1_data = [0.005 0.01 0.02 0.04];

% Model functions
t = -5:6000;
t_short = -5:3000;
expfun = @(b,x)(b(1).*exp(b(2)./(x+500))+b(3));
expfun2 = @(b,x)(b(1)./(1+b(2).*exp(b(3).*x))+b(4));
normfun = @(b,x)(b(1).*exp(-(x-b(2))./b(3)).^2)+b(4);
linfun = @(c,x)(c(1).*x+c(2));

% Curve fits
% Ca = nlinfit(Re_list,Ca_data,expfun,[1636.4 -1.2515 -1636.4])
Ca = nlinfit(Re_list,Ca_data,expfun,[7667.1 -0.6576 -7666.3])
% Ca = nlinfit(Re_list,Ca_data,expfun2,[-6 1 -1e-3 1])
y = expfun(Ca,t);
figure(1)
hold on
plot(Re_list,Ca_data,'.')
plot(t,y,'r')
title('Ca')
hold off
grid on

% Cn = nlinfit(Re_list,Cn_data,expfun,[16911 1.0087 -16907])
% Cn = nlinfit(Re_list,Cn_data,expfun,[16907 2.54 -16910])
Cn = nlinfit(Re_list,Cn_data,normfun,[141.1667 -413.8958 1262.2 7.759])
y = normfun(Cn,t);
figure(2)
hold on
plot(Re_list,Cn_data,'.')
plot(t,y,'r')
title('Cn')
hold off
grid on

% Cn1 = nlinfit(Re_list,Cn1_data,expfun,[2.3885 138.7553 -1.6596])
% Cn1 = nlinfit(Re_list,Cn1_data,expfun,[0.1253 1959.7 0.62])
Cn1 = nlinfit(Re_list,Cn1_data,normfun,[32.6449 -1258.5 926.2746 0.8251])
y = normfun(Cn1,t);
figure(3)
hold on
plot(Re_list,Cn1_data,'.')
plot(t,y,'r')
title('Cn1')
hold off
grid on

% Cnr = nlinfit(Re_list,Cnr_data,expfun,[-4.0471 99.7255 3.6854])
% Cnr = nlinfit(Re_list,Cnr_data,expfun,[-0.1737 1818.2 -0.203])
Cnr = nlinfit(Re_list,Cnr_data,normfun,[-10.577 -681.3791 931.9205 -0.4824])
y = normfun(Cnr,t);
figure(4)
hold on
plot(Re_list,Cnr_data,'.')
plot(t,y,'r')
title('Cnr')
hold off
grid on

% Csf1 = nlinfit(Re_list,Csf1_data,expfun,[2.3885 138.7553 -1.6596])
% Csf1 = nlinfit(Re_list,Csf1_data,expfun,[0.1253 1959.7 0.62])
Csf1 = nlinfit(Re_list,Csf1_data,normfun,[32.6455 -1258.5 926.2815 0.8251])
y = normfun(Csf1,t);
figure(5)
hold on
plot(Re_list,Csf1_data,'.')
plot(t,y,'r')
title('Csf1')
hold off
grid on

Cl = nlinfit(Re_list,Cl_data,linfun,[8.9964e-9 8.3333e-8])
y = linfun(Cl,t);
figure(6)
hold on
plot(Re_list,Cl_data,'.')
plot(t,y,'r')
title('Cl')
hold off
grid on

% Clp = nlinfit(Re_list,Clp_data,expfun,[0.1056 -0.4015 -0.1056])
Clp = nlinfit(Re_list,Clp_data,expfun,[0.1056 -0.9977 -0.1056])
y = expfun(Clp,t);
figure(7)
hold on
plot(Re_list,Clp_data,'.')
plot(t,y,'r')
title('Clp')
hold off
grid on

% Clphi = nlinfit(Re_list,Clphi_data,linfun,[-447.8853 3333.3])
% y = linfun(Clphi,t);
% figure(8)
% hold on
% plot(Re_list,Clphi_data,'.')
% plot(t,y,'r')
% title('Clphi')
% hold off
% grid on

% Csm1 = nlinfit(Re_list,Csm1_data,linfun,[1.3333e-5 1.9717e-14])
% y = linfun(Csm1,t);
% figure(9)
% hold on
% plot(Re_list,Csm1_data,'.')
% plot(t,y,'r')
% title('Csm1')
% hold off
% grid on

% Csm2 = nlinfit(Re_list,Csm2_data,expfun,[7.2642 -1.2278 -7.2792])
Csm2 = nlinfit(Re_list,Csm2_data,expfun,[33.0106 -0.6674 -33.0221])
y = expfun(Csm2,t);
figure(10)
hold on
plot(Re_list,Csm2_data,'.')
plot(t,y,'r')
title('Csm2')
hold off
grid on

% Cm = nlinfit(Re_list,Cm_data,linfun,[3.3287e-6 2.0833e-5])
% y = linfun(Cm,t);
% figure(11)
% hold on
% plot(Re_list,Cm_data,'.')
% plot(t,y,'r')
% title('Cm')
% hold off
% grid on

% Cmq = nlinfit(Re_list,Cmq_data,expfun,[-4.0471 99.7253 3.6854])
Cmq = nlinfit(Re_list,Cmq_data,expfun,[-0.1737 1818.2 -0.203])
y = expfun(Cmq,t);
figure(12)
hold on
plot(Re_list,Cmq_data,'.')
plot(t,y,'r')
title('Cmq')
hold off
grid on

% Cm0 = nlinfit(Re_list,Cm0_data,expfun,[11.3249 -2.4855 -11.3933])
Cm0 = nlinfit(Re_list,Cm0_data,expfun,[58.0969 -1.2017 -58.154])
y = expfun(Cm0,t);
figure(13)
hold on
plot(Re_list,Cm0_data,'.')
plot(t,y,'r')
title('Cm0')
hold off
grid on

% Cm1 = nlinfit(Re_list_short,Cm1_data,linfun,[1.3333e-5 -2.6818e-14])
% y = linfun(Cm1,t_short);
% figure(14)
% hold on
% plot(Re_list_short,Cm1_data,'.')
% plot(t_short,y,'r')
% title('Cm1')
% hold off
% grid on