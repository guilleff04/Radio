%% --- Calculo CNR con difraccion por tierra esferica (reflexion) ---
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
d=70e3; % m
lat=43.093333; % ºN
lon=-1.651122; % ºO
h1=20; % m
ee1=40; % m
h2=10; % m
ee2=85; % m

% --- Parametros antenas ---
% Polarizacion vertical
G_max=34; % dB

% --- Parametros equipos---
MTBF=880000; % h
MTTR=4; % h


% -- Parametros receptor ---
Lt=0.7; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);
G_amp=20; % dB
g_amp=10^(G_amp/10);
F_amp=3; % dB
f_amp=10^(F_amp/10);
T_amp=To*(f_amp-1);
L_1=10; % dB
l_1=10^(L_1/10);
T_1=To*(l_1-1);
L_2=8; % dB
l_2=10^(L_2/10);
T_2=To*(l_2-1);
G_CAG=30; % dB
g_CAG=10^(G_CAG/10);
F_CAG=6; % dB
f_CAG=10^(F_CAG/10);
T_CAG=To*(f_CAG-1);


Rb=256e6; % bps
M=64;
Rb_info=Rb*4/7; % bps
b_n=Rb/log2(M);

% --- Parametros transmisor ---
f=38e9; % Hz
lambda=c/f; % m
Ptx=26; % dBm
horizontal=0;



% --- Parametros desvanecimiento ---
% ATV
k_g=0.1284;
alfa=0.9630;

% --- Parametros reflexion ---
sigma_ee=0.01;
sigma=0.01;
epsilon_r=15;

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
[Lad_ref, Lad_dif_te] = Calcular_Lad_ref(lambda, Rt, d, f, K, h1, ee1, h2, ee2, sigma_ee, epsilon_r, sigma, horizontal);
Lb=Lbf+Latm+Lad_ref+Lad_dif_te;
TH=Ptx-Lt+G_max-Lb+G_max-Lt

TH_a=TH+Lt;
TH_dem=TH+G_amp-L_1-L_2+G_CAG;
n_a=K_B*b_n*To; % W
N_a=10*log10(n_a)+30; % dBm
n_t=K_B*b_n*(To/lt+T_t/lt); % W
N_t=10*log10(n_t)+30; % dBm
T_eq=To*g_amp*g_CAG/(lt*l_1*l_2)+T_t*g_amp*g_CAG/(l_1*l_2)+T_amp*g_amp*g_CAG/(lt*l_1*l_2)+T_1*g_CAG/(l_1*l_2)+T_2*g_CAG/l_2+T_CAG*g_CAG;
n_dem=K_B*b_n*T_eq; % W
N_dem=10*log10(n_dem)+30; % dBm
CNR_a=TH_a-N_a; % dB
CNR_t=TH-N_t; % dB
CNR_dem=TH_dem-N_dem; % dB

fprintf("-------------------------------------------------\n");
fprintf("Perdidas por difraccion de tierra esferica = %f dB\n", Lad_dif_te);
fprintf("Perdidas en espacio libre = %f dB\n", Lbf);
fprintf("Perdidas por gases = %f dB\n", Latm);
fprintf("Perdidas basicas, Lb = %f dB\n", Lb);
fprintf("Umbral en los terminales, TH = %f dBm\n", TH);
fprintf("Ruido en los terminales = %d W\n", n_t);
fprintf("Ruido en los terminales = %f dBm\n", N_t);
fprintf("CNR en los terminales = %f dBm\n", CNR_t);
fprintf("Umbral en la antena, TH_a = %f dBm\n", TH_a);
fprintf("Ruido en la antena = %d W\n", n_a);
fprintf("Ruido en la antena = %f dBm\n", N_a);
fprintf("CNR en la antena = %f dBm\n", CNR_a);
fprintf("Umbral en la entrada al demodulador, TH = %f dBm\n", TH_dem);
fprintf("Ruido en la entrada al demodulador = %d W\n", n_dem);
fprintf("Ruido en la entrada al demodulador = %f dBm\n", N_dem);
fprintf("CNR en la entrada al demodulador = %f dBm\n", CNR_dem);
fprintf("-------------------------------------------------\n");

