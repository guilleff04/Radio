%% --- Calculo de Factor de ruido y MTTR (inverso de un radioenlace normal) ---
clc 
clear

% --- CONSTANTES ----
c=3e8; % m/s
Rt=earthRadius('m'); % m
K=4/3;
K_B=1.38e-23; % J/K
To=290; % ºK
p=0.01; % %

% --- Parametros radioenlace ---
d=21e3; % m
lat=47.487542; % ºN
lon=19.003292; % ºE
U=0.07; 

% --- Parametros antenas ---
% Polarizacion vertical
G_max=42.8; % dB
G_4_grados=G_max-22; % dB

% --- Parametros equipos---
MTBF=880000; % h


% -- Parametros ruido ---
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


Rb=40e6; % bps
M=16;
b_n=Rb/log2(M);
degradacion=1.5; % dB
CNR_min=11; % dB

% --- Parametros transmisor ---
f=28.5e9; % Hz
lambda=c/f; % m
Ptx_CN=3.5; % dBm
Ptx_CMD=31.2; % dBm

% --- Parametros desvanecimiento ---
% ATV
k_g=(0.2051+0.2224)/2;
alfa=(0.9679+0.9580)/2;

% --- Apartado a) ---
[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb=Lbf+Latm;

TH_B=Ptx_CN-Lt+G_max-Lb+G_4_grados-Lt; % dBm
N_B=TH_B-(CNR_min+degradacion)-30; % dBm
n_B=10^(N_B/10); % W
T_eq_B=n_B/(K_B*b_n);
T_amp=(T_eq_B-(To/lt+T_t/lt+T_LNA+T_mez/g_LNA))*g_LNA/l_mez;
f_amp=T_amp/To+1;
F_amp=10*log10(f_amp);

fprintf("-------------------------------------------------\n");
fprintf(" --- Apartado a) ---\n");
fprintf("CNR real = %f dB\n", CNR_min+degradacion);
fprintf("Umbral a la salida de los terminales, TH = %f dBm\n", TH_B);
fprintf("Ruido total equivalente en B = %f dBW\n", N_B);
fprintf("Ruido total equivalente en B = %d W\n", n_B);
fprintf("Temperatura total equivalente en B = %f K\n", T_eq_B);
fprintf("Temperatura equivalente del amplificador = %f K\n", T_amp);
fprintf("Factor de ruido del amplificador, f_amp = %f \n", f_amp);
fprintf("Figura de ruido del amplificador, F_amp = %f \n", F_amp);
fprintf("-------------------------------------------------\n");

% --- Apartado b) ---
[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
F_q=Ptx_CMD-Ptx_CN;
[F0_01, q1, q2]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g, alfa, F_q);
q=max(q1,q2);
U_eq=U-q;
MTTR=((U_eq/200)*MTBF)/(1-(U_eq/200));

fprintf("-------------------------------------------------\n");
fprintf(" --- Apartado b) ---\n");
fprintf("R0_01 = %f mm/h\n", R0_01);
fprintf("Margen de desvanecimiento, MD = F_q = %f dB\n", F_q);
fprintf("Margen de desvanecimiento para 0.01%%, F0.01 = %f dB\n", F0_01);
fprintf("Indisponibilidad por lluvia, q = %f %%\n", q);
fprintf("Indisponibilidad total U = %f %%\n", U);
fprintf("Indisponibilidad de un equipo U_eq = %f %%\n", U_eq);
fprintf("Tiempo de mantenimiento, MTTR = %f h\n", MTTR);
fprintf("-------------------------------------------------\n");