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
d=46e3; % m
h_et1=15;
ee_et1=460;
h_et2=27;
ee_et2=530;

do1=[11750; 22300; 30400; 37600];
eeo=[455; 486; 493; 527]; % 



% --- Parametros antenas ---
% Polarizacion horizontal
G_max=39.1; % dB
XPD_a=30; % dB

% --- Parametros equipos---
MTBF=880000; % h
MTTR=4; % h


% -- Parametros receptor ---
Lt=1.1; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);
F=4; % dB
f=10^(F/10);
T_rx=To*(f-1);

Rb=256e6; % bps
M=32;
Rb_info=Rb*4/7
degradacion=1.25; % dB

% --- Parametros transmisor ---
f=23e9; % Hz
lambda=c/f; % m
Ptx_CN=35.8;
Ptx_CMD=51.3; % dBm
MD=Ptx_CMD-Ptx_CN;


% --- Parametros desvanecimiento ---
% ATV
k_g=0.1284;
alfa=0.9630;

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f)
Uni=0;
[Lad_dif] = Calcular_Lad_dif(lambda, Rt, d, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, Uni);
Lb=Lbf+Latm+Lad_dif
TH=Ptx_CN-Lt+G_max-Lb+G_max-Lt

T_eq=To/lt+T_t/lt+T_rx
no_dem=K_B*T_eq; % W
No_dem=10*log10(no_dem)+30 % dBm
Eb_No_real=TH-No_dem-10*log10(Rb_info)
Eb_No_ideal=Eb_No_real-degradacion