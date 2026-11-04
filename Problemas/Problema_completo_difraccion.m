clc 
clear

% --- CONSTANTES ---
c=3e8; % m/s
Rt=earthRadius('m'); % m
K=4/3;
K_B=1.38e-23; % J/K
To=290; % ºK
p=0.01; % %

% --- Datos radioenlace ---
f=23e9; % Hz
lambda=c/f; % m
h1=35; % m
e1=180; % m
h2=10; % m
e2=290; % m
d=21e3; % m

% --- Obstaculos -> Difraccion ---
do1=[4e3; 14e3; 19e3];
eeo=[233; 267; 286];
Uni=0;

% --- Parámetros antena  --- 
G_max=23; % dB
G_4=14; % dB

% --- Parametros transmisor ---
Ptx=32; % dBm
Lt1=1.5; % dB

% --- Parametros receptor --- 
Lt2=2; % dB
lt2=10^(Lt2/10);

G_LNA=14; % dB
g_LNA=10^(G_LNA/10);
F_LNA=4; % dB
f_LNA=10^(F_LNA/10);

G_mez=8; % dB
g_mez=10^(G_mez/10);
F_mez=10; % dB
f_mez=10^(F_mez/10);

L_ATV=18; % dB
l_ATV=10^(L_ATV/10);

T_t=To*(lt2-1); % ºK
T_LNA=To*(f_LNA-1); % ºK
T_mez=To*(f_mez-1); % ºK
T_ATV=To*(l_ATV-1); % ºK

% --- Parametros ruido ---
Rb_total=60e6; % bps
M=16;
b_n=Rb_total/log2(M);
CNR=17; % dB

% --- Apartado a) ---
Ptx_dBW=Ptx-30;
[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
[Lad_dif] = Calcular_Lad_dif(lambda, Rt, d, K, h1, e1, h2, e2, do1, eeo, Uni);
Lad=Latm+Lad_dif;
fprintf("Perdidas adicionales, Lad = %f dB\n", Lad);

flujo = Ptx_dBW-Lt1+G_4-Lad-10*log10(4*pi*d^2);
fprintf("Flujo recibido= %f dBW/m2\n", flujo);

% --- Apartado b) ---
T_eq=To/lt2+T_t/lt2+T_LNA+T_mez/g_LNA+T_ATV/(g_LNA*g_mez);
fprintf("Temperatura equivalente total en B = %f K\n", T_eq);
n=K_B*b_n*T_eq*10^3; % mW
fprintf("Ruido equivalente en B = %f mW\n", n);
N=10*log10(n);
fprintf("Ruido equivalente en B = %f dB\n", n);

TH=CNR+N;
fprintf("Umbral a la salida de los terminales, TH = %f dBm\n", TH);