clc
clear

f=23e9; % Hz
c=3e8; % m/s
lambda=c/f; % m

G_max=46.3; % dB


K_B=1.38e-23; % J/K
To=290; % K
Rb=271.25e6; % bps
M=128;
b_n=Rb/log2(M);
k_s=4;
n=7; 
Rb_info=Rb*k_s/n;
alfa_roll=0.2;

Lt=1; %  dB
lt=10^(Lt/10);
T_t=To*(lt-1);
G_LNA=20; % dB
g_LNA=10^(G_LNA/10);
F_LNA=4; % dB
f_LNA=10^(F_LNA/10);
T_LNA=To*(f_LNA-1);
G_mez=10; % dB
g_mez=10^(G_mez/10);
F_mez=10; % dB
f_mez=10^(F_mez/10);
T_mez=To*(f_mez-1);
L_ATV=25; % dB
l_ATV=10^(L_ATV/10);
T_ATV=To*(l_ATV-1);

MTTR=84; % h
MTBF=255000; % h

lat=13.041643; % ºN
lon=77.039904; % ºE
k_g_h=0.1286;
alfa_h=1.0214;

PIRE=66; % dBm
d=30e3; % m

MD=L_ATV;
F_q=MD;
[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(0.01,lat,lon,0);
[F0_01_h, q1_h, q2_h]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g_h, alfa_h, F_q);

U_eq=2*(MTTR/(MTTR+MTBF))*100;
fprintf("U_eq = %f %%\n", U_eq);
U_h=U_eq+q1_h;
fprintf("U= %f %%\n", U_h);


[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb = Lbf+Latm;

Prx_CN=PIRE-Lb+G_max-Lt;
TH=Prx_CN-MD;
fprintf("TH = %f dBm\n", TH);
T_eq=To/lt+T_t/lt+T_LNA+T_mez/g_LNA+T_ATV/(g_LNA*g_mez);
fprintf("T_eq = %d K \n", T_eq);
no=(K_B*T_eq)*10^3; % mW
fprintf("no = %d mW \n", no);
No=10*log10(no);
fprintf("No = %d dBm \n", No);

CNoR=TH-No;
fprintf("CNoR = %d dB \n", CNoR);
Eb_No=CNoR-10*log10(Rb_info);
fprintf("Eb/No = %d dB \n", Eb_No);

Eb_No_ideal=17.5;
degradacion=Eb_No-Eb_No_ideal;
fprintf("Degradacion = %d dB \n", degradacion);

% TH_dem=PIRE-Lb+G_max-Lt+G_LNA+G_mez-L_ATV;
% fprintf("TH_dem = %f dBm\n", TH_dem);
% Teq=(To*g_LNA*g_mez/(lt*l_ATV))+(T_t*g_LNA*g_mez/(lt*l_ATV))+(T_LNA*g_LNA*g_mez/l_ATV)+(T_mez*g_mez/l_ATV)+(T_ATV/l_ATV);
% fprintf("Teq = %d K \n", Teq);
% no_dem=K_B*Teq;
% fprintf("no_dem = %d W\n", no_dem);
% No_dem=10*log10(no_dem*10^3);
% fprintf("No_dem = %f dBm\n", No_dem);
% CNoR=TH_dem-No_dem;
% fprintf("CNoR = %f dB\n", CNoR);
% Eb_no=CNoR-10*log10(Rb_info);
% fprintf("Eb/N0 = %f dB\n", Eb_no);
% Eb_no_ideal=17.5;
% fprintf("Eb/N0_ideal = %f dB\n", Eb_no_ideal);
% degradacion= Eb_no-Eb_no_ideal;
% fprintf("Degradacion = %f dB\n", degradacion);