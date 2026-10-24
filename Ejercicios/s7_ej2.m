clc
clear

f=23e9; % Hz
c=3e8; % m/s
lambda=c/f; % m

G_max=46.3; % dB
Lt=1; %  dB
lt=10^(Lt/10);

K_B=1.38e-23; % J/K
To=290; % K
Rb=271.25e6; % bps
M=128;
b_n=Rb/log2(M);
k_s=4;
n=7; 
Rb_info=Rb*k_s/n;
alfa_roll=0.2;
G_LNA=20; % dB
g_LNA=10^(G_LNA/10);
F_LNA=6; % dB
f_LNA=10^(F_LNA/10);
G_mez=10; % dB
g_mez=10^(G_mez/10);
F_mez=15; % dB
f_mez=10^(F_mez/10);
L_ATV=25; % dB
l_ATV=10^(L_ATV/10);

MTTR=84; % h
MTBF=255000; % h

lat=13.041643; % ºN
lon=77.039904; % ºE
k_g_h=0.1286;
alfa_h=1.0214;
k_g_v=0.1284;
alfa_v=0.9630;

PIRE=63; % dBm
d=30e3; % m

MD=L_ATV;
F_q=MD;
[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(0.01,lat,lon,0);
[F0_01_h, q1_h, q2_h]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g_h, alfa_h, F_q);
[F0_01_v, q1_v, q2_v]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g_v, alfa_v, F_q);

U_eq=2*(MTTR/(MTTR+MTBF))*100;
fprintf("U_eq = %f %%\n", U_eq);
U_h=U_eq+q1_h;
fprintf("U_h = %f %%\n", U_h);
U_v=U_eq+q1_v;
fprintf("U_v = %f %%\n", U_v);

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb = Lbf+Latm;

TH_dem=PIRE-Lb+G_max-Lt+G_LNA+G_mez-L_ATV;
fprintf("TH_dem = %f dBm\n", TH_dem);
n_dem=K_B*b_n*To*(((l_ATV-1)+g_mez*((f_mez-1)+g_LNA*((f_LNA-1)+((lt-1)+1)/lt)))/l_ATV);
fprintf("n_dem = %f W\n", n_dem);
N_dem=10*log10(n_dem*10^3);
fprintf("N_dem = %f dBm\n", N_dem);
CNR=TH_dem-N_dem;
fprintf("CNR = %f dB\n", CNR);
Eb_no=CNR+10*log10(b_n/Rb_info);
fprintf("Eb/N0 = %f dB\n", Eb_no);