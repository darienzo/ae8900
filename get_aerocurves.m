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
t = 375:6000;
t_short = 375:3000;
expfun = @(b,x)(b(1).*exp(b(2)./x)+b(3));
linfun = @(c,x)(c(1).*x+c(2));

% Curve fits
Ca = nlinfit(Re_list,Ca_data,expfun,[1636.4 -1.2515 -1636.4])
y = Ca(1)*exp(Ca(2)./t)+Ca(3);
figure(1)
hold on
plot(Re_list,Ca_data,'.')
plot(t,y,'r')
hold off
grid on

Cn = nlinfit(Re_list,Cn_data,expfun,[16911 1.0087 -16907])
y = Cn(1)*exp(Cn(2)./t)+Cn(3);
figure(2)
hold on
plot(Re_list,Cn_data,'.')
plot(t,y,'r')
hold off
grid on

Cn1 = nlinfit(Re_list,Cn1_data,expfun,[2.3885 138.7553 -1.6596])
y = Cn1(1)*exp(Cn1(2)./t)+Cn1(3);
figure(3)
hold on
plot(Re_list,Cn1_data,'.')
plot(t,y,'r')
hold off
grid on

Cnr = nlinfit(Re_list,Cnr_data,expfun,[-4.0471 99.7255 3.6854])
y = Cnr(1)*exp(Cnr(2)./t)+Cnr(3);
figure(4)
hold on
plot(Re_list,Cnr_data,'.')
plot(t,y,'r')
hold off
grid on

Csf1 = nlinfit(Re_list,Csf1_data,expfun,[2.3885 138.7553 -1.6596])
y = Csf1(1)*exp(Csf1(2)./t)+Csf1(3);
figure(5)
hold on
plot(Re_list,Csf1_data,'.')
plot(t,y,'r')
hold off
grid on

Cl = nlinfit(Re_list,Cl_data,linfun,[8.9964e-9 8.3333e-8])
y = Cl(1)*t+Cl(2);
figure(6)
hold on
plot(Re_list,Cl_data,'.')
plot(t,y,'r')
hold off
grid on

Clp = nlinfit(Re_list,Clp_data,expfun,[0.1056 -0.4015 -0.1056])
y = Clp(1)*exp(Clp(2)./t)+Clp(3);
figure(7)
hold on
plot(Re_list,Clp_data,'.')
plot(t,y,'r')
hold off
grid on

Clphi = nlinfit(Re_list,Clphi_data,linfun,[-447.8853 3333.3])
y = Clphi(1)*t+Clphi(2);
figure(8)
hold on
plot(Re_list,Clphi_data,'.')
plot(t,y,'r')
hold off
grid on

Csm1 = nlinfit(Re_list,Csm1_data,linfun,[1.3333e-5 1.9717e-14])
y = Csm1(1)*t+Csm1(2);
figure(9)
hold on
plot(Re_list,Csm1_data,'.')
plot(t,y,'r')
hold off
grid on

Csm2 = nlinfit(Re_list,Csm2_data,expfun,[7.2642 -1.2278 -7.2792])
y = Csm2(1)*exp(Csm2(2)./t)+Csm2(3);
figure(10)
hold on
plot(Re_list,Csm2_data,'.')
plot(t,y,'r')
hold off
grid on

Cm = nlinfit(Re_list,Cm_data,linfun,[3.3287e-6 2.0833e-5])
y = Cm(1)*t+Cm(2);
figure(11)
hold on
plot(Re_list,Cm_data,'.')
plot(t,y,'r')
hold off
grid on

Cmq = nlinfit(Re_list,Cmq_data,expfun,[-4.0471 99.7253 3.6854])
y = Cmq(1)*exp(Cmq(2)./t)+Cmq(3);
figure(12)
hold on
plot(Re_list,Cmq_data,'.')
plot(t,y,'r')
hold off
grid on

Cm0 = nlinfit(Re_list,Cm0_data,expfun,[11.3249 -2.4855 -11.3933])
y = Cm0(1)*exp(Cm0(2)./t)+Cm0(3);
figure(13)
hold on
plot(Re_list,Cm0_data,'.')
plot(t,y,'r')
hold off
grid on

Cm1 = nlinfit(Re_list_short,Cm1_data,linfun,[1.3333e-5 -2.6818e-14])
y = Cm1(1)*t_short+Cm1(2);
figure(14)
hold on
plot(Re_list_short,Cm1_data,'.')
plot(t_short,y,'r')
hold off
grid on