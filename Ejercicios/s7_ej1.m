clc
clear

f=28.5e9; % Hz
c=3e8; % m/s
lambda=c/f; % m
K=4/3;
Rt=earthRadius('m');
d=21e3; % m

desviacion=4; % º
G_max=42.8; % dBi
G_desv=G_max-21; % dB
Lt=1; % dB
lt=10^(Lt/10);
G_LNA=15; % dB
g_LNA=10^(G_LNA/10);
F_LNA=5; % dB
f_LNA=10^(F_LNA/10);
L_mez=8; % dB
l_mez=10^(L_mez/10);
G_amp=18; % dB
g_amp=10^(G_amp/10);

MTTR=104; % h
MTBF=880000; % h

Ptx_CN=10; % dBm
Ptx_CMD=20; % dBm

Rb=40e6; % bps
M=16;
b_n=Rb/log2(M);
K_B=1.38e-23; % J/K
To=290; % K
alfa_roll=0.4;
degradacion=1.5; % dB
CNR_min=11; %dB

lat=47.487542; % ºN
lon=19.003292; % ºE
k_g=0.2051;
alfa=0.9679;

%Condiciones máximo desvanecimiento
[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb = Lbf+Latm;
TH_dem = Ptx_CMD-Lt+G_max-Lb+G_desv-Lt+G_LNA-L_mez+G_amp;
fprintf("TH_dem = %f dBm \n", TH_dem);

N_dem=TH_dem-CNR_min+degradacion;
fprintf("N_dem = %f dBm \n", N_dem);
n_dem=(10^(N_dem/10))*10^(-3); % W
fprintf("n_dem = %d W \n", n_dem);

f_amp=n_dem/(K_B*To*b_n*g_amp)-l_mez*((l_mez-1)+g_LNA*((f_LNA-1)+lt*((lt-1)+1)))+1;
fprintf("f_amp = %f \n", f_amp);
F_amp=10*log10(f_amp);
fprintf("F_amp = %f dB \n", F_amp);

MD = abs(Ptx_CN-Ptx_CMD);
F_q = MD;
fprintf("F_q = %f dB \n", F_q);

[R0_01,~,~,~,~] = itur_p0837_7_annex1(0.01,lat,lon,0);
[F0_01, q1, q2]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g, alfa, F_q);

U=0.003;
U_eq = U-q1;
fprintf("U_eq = %f %% \n", U_eq);
MTTR=(U_eq*MTBF/200)/(1-U_eq/200);
fprintf("MTTR = %f h \n", MTTR);