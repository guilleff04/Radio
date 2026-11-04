%% --- Calculo Ptx conocida indisponibilidad, y de Prx parasita (Despolarizacion por lluvia) ---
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
d=25e3; % m
lat=39.8628; % ºN
lon=-4.0273; % ºO
U=0.03; 

% --- Parametros antenas ---
% Polarizacion vertical
G_max=40.5; % dB
XPD_a=30; % dB

% --- Parametros equipos---
MTBF=880000; % h
MTTR=4; % h


% -- Parametros receptor ---
Lt=1; % dB
TH=-78; % dBm

% --- Parametros transmisor ---
f=23e9; % Hz
lambda=c/f; % m


% --- Parametros desvanecimiento ---
% ATV
k_g=0.1284;
alfa=0.9630;

U_eq=2*(MTTR/(MTBF+MTTR))*100;
q=U-U_eq;
[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
[F0_01, F_q]=Calcular_desvanecimiento_terrenal(f, d, R0_01, k_g, alfa, q);
MD=F_q;
[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb=Lbf+Latm;
Ptx=TH+MD-(-Lt+G_max-Lb+G_max-Lt);
[XPD_U]=Calcular_despolarizacion_terrenal(f, F_q);
Prx_p=Ptx-Lt+G_max-Lb-MD-XPD_U+G_max-XPD_a-Lt;

fprintf("-------------------------------------------------\n");
fprintf("Indisponibilidad total U = %f %%\n", U);
fprintf("Indisponibilidad por equipos, U_eq = %f %%\n", U_eq);
fprintf("Indisponibilidad por lluvia, q = %f %%\n", q);
fprintf("R0_01 = %f mm/h\n", R0_01);
fprintf("Margen de desvanecimiento para 0.01%%, F0.01 = %f dB\n", F0_01);
fprintf("Margen de desvanecimiento, MD = F_q = %f dB\n", F_q);
fprintf("Perdidas en el espacio libre, Lbf = %f dB\n", Lbf);
fprintf("Perdidas adicionales por gases, Latm = %f dB\n", Latm);
fprintf("Perdidas totales, Lb = %f dB\n", Lb);
fprintf("Potencia de transmisión, Ptx = %f dBm\n", Ptx);
fprintf("Despolarización por lluvia, XPD_U = %f dB\n", XPD_U);
fprintf("Potencia de recepción parasita, Prx_p = %f dBm\n", Prx_p);
fprintf("-------------------------------------------------\n");