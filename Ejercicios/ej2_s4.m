clear
clc

% 

f=38.5e9; %Hz
c=3e8; %m/s
lambda=c/f; %m
Rt=6371e3; %m
K=4/3;

h_et1=4; %m
ee_et1=18; %m
h_et2=4; %m
ee_et2=51; %m
d=20e3; %m
G_max=46.3; %dBi
G_0_35=46.3-3; %dBi
Lt=2; %dB
TH=-80; %dBm
Ptx=12; %dBm
sigma_ee=0; %S/m
epsilon_r=70; %-
sigma=5; %S/m
horizontal=0; %1 horizontal, 0 vertical

do1=[4.5e3; 14e3; 26.2e3]; %m
eeo=[317; 289; 311]; %m
lat = 37.5990;   % ° N  
lon = 24.9057;   % ° E  

Uni=0;

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
[Lad_ref, Lad_dif_te] = Calcular_Lad_ref(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, sigma_ee, epsilon_r, sigma, horizontal);

Lb = Lbf + Latm + Lad_ref + Lad_dif_te;
fprintf("Lb = %d dB.\n", Lb);

Prx = Ptx+G_0_35-Lt-Lb+G_max-Lt;  
fprintf("Prx = %d dBm.\n", Prx);

MD = Prx-TH;
fprintf("MD = %d dB.\n", MD);

[Rp,P0,~,~,~] = itur_p0837_7_annex1(0.01,lat,lon,0);
fprintf("R_0.01 = %d mm/h.\n", Rp);
fprintf("P0 = %d.\n", P0);