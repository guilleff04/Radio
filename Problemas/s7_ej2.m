%% --- Calculo indisponibilidad y degradacion completo ---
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
d=30e3; % m
lat=13.041643; % ºN
lon=77.039904; % ºE

% --- Parametros antenas ---
% Polarizacion vertical
G_max=46.3; % dB


% --- Parametros equipos---
MTBF=255000; % h
MTTR=84; % h


% -- Parametros ruido ---
Lt=1; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);
G_LNA=20; % dB
g_LNA=10^(G_LNA/10);
F_LNA=4; % dB
f_LNA=10^(F_LNA/10);
T_LNA=To*(f_LNA-1);
G_mez=10; % dB
g_mez=10^(G_mez/10);
F_mez=10
f_mez=10^(F_mez/10);
T_mez=To*(f_mez-1);
L_ATV=25; % dB
l_ATV=10^(L_ATV/10);
T_ATV=To*(l_ATV-1);


Rb=271.25e6; % bps
M=128;
Rb_info=Rb*4/7; % bps
b_n=Rb/log2(M);

Eb_No_min=17.5; % dB


% --- Parametros transmisor ---
f=23e9; % Hz
lambda=c/f; % m
PIRE=66; % dBm

% --- Parametros desvanecimiento ---
% ATV
k_g=0.1286;
alfa=1.0214;

% --- Calculo indisponibilidad ---
F_q=L_ATV;
[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
[F0_01, q1, q2]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g, alfa, F_q)
q=max(q1,q2);
U_eq=2*(MTTR/(MTTR+MTBF))*100;
U=U_eq+q;

fprintf("-------------------------------------------------\n");
fprintf(" --- Apartado a) ---\n");
fprintf("R0_01 = %f mm/h\n", R0_01);
fprintf("Margen de desvanecimiento, MD = F_q = %f dB\n", F_q);
fprintf("Margen de desvanecimiento para 0.01%%, F0.01 = %f dB\n", F0_01);
fprintf("Indisponibilidad por lluvia, q = %f %%\n", q);
fprintf("Indisponibilidad total U = %f %%\n", U);
fprintf("Indisponibilidad de un equipo U_eq = %f %%\n", U_eq);
fprintf("-------------------------------------------------\n");

% --- Calculo degradacion ---
[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb=Lbf+Latm; % dB
MD=F_q;
TH_B=PIRE-Lb+G_max-Lt-MD; % dBm
T_eq_B=To/lt+T_t/lt+T_LNA+T_mez/g_LNA+T_ATV/(g_LNA*g_mez); %K
no_B=K_B*T_eq_B; % W
No_B=10*log10(no_B)+30; % dBm
Eb_No_real=TH_B-No_B-10*log10(Rb_info); % dB
degradacion=Eb_No_real-Eb_No_min;

fprintf("-------------------------------------------------\n");
fprintf(" --- Apartado b) ---\n");
fprintf("Umbral a la salida de los terminales, TH = %f dBm\n", TH_B);
fprintf("Temperatura total equivalente en B = %f K\n", T_eq_B);
fprintf("Ruido total equivalente en B = %d W\n", no_B);
fprintf("Ruido total equivalente en B = %f dBm\n", No_B);
fprintf("CNR minima = %f dB\n", Eb_No_min);
fprintf("CNR real = %f dB\n", Eb_No_real);
fprintf("degradacion = %f dB\n", degradacion);
fprintf("-------------------------------------------------\n");
