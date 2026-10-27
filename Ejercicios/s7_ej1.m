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
G_desv=G_max-22; % dB

Rb=40e6; % bps
M=16;
b_n=Rb/log2(M);
K_B=1.38e-23; % J/K
To=290; % K
alfa_roll=0.4;
degradacion=1.5; % dB
CNR_min=11; %dB

Lt=1; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);
G_LNA=15; % dB
g_LNA=10^(G_LNA/10);
F_LNA=5; % dB
f_LNA=10^(F_LNA/10);
T_LNA=To*(f_LNA-1);
L_mez=8; % dB
l_mez=10^(L_mez/10);
T_mez=To*(l_mez-1);
G_amp=18; % dB
g_amp=10^(G_amp/10);


MTBF=880000; % h

Ptx_CN=3.5; % dBm
Ptx_CMD=31.2; % dBm

lat=47.487542; % ºN
lon=19.003292; % ºE
k_g=0.2137;
alfa=0.9629;

%Condiciones máximo desvanecimiento
[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb = Lbf+Latm;

TH=Ptx_CN-Lt+G_max-Lb+G_desv-Lt;
fprintf("TH = %f dBm \n", TH);
N_ter=TH-CNR_min-degradacion;
fprintf("N_ter = %f dBm \n", N_ter);
n_ter=(10^((N_ter-30)/10)); % W
fprintf("n_ter = %d W \n", n_ter);

T_total_eq=n_ter/(K_B*b_n);
fprintf("T_total_eq = %d K \n", T_total_eq);
aux=T_total_eq-(To/lt+T_t/lt+T_LNA+T_mez/g_LNA);
fprintf("T_amp*l_mez/g_LNA = %d K \n", aux);
T_amp=aux*g_LNA/l_mez;
fprintf("T_amp = %d K \n", T_amp);
f_amp=(T_amp/To)+1;
fprintf("f_amp = %d \n", f_amp);
F_amp=10*log10(f_amp);
fprintf("F_amp = %d dB \n", F_amp);


%Hacer el ruido equivalente en el punto B

MD = abs(Ptx_CN-Ptx_CMD);
F_q = MD;
fprintf("F_q = %f dB \n", F_q);

[R0_01,~,~,~,~] = itur_p0837_7_annex1(0.01,lat,lon,0);
[F0_01, q1, q2]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g, alfa, F_q);

U=0.07;
U_eq = U-q1;
fprintf("U_eq = %f %% \n", U_eq);
MTTR=(U_eq*MTBF/200)/(1-U_eq/200);
fprintf("MTTR = %f h \n", MTTR);