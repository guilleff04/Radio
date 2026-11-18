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
lat=41.893364; % ºN
lon=12.493355; % ºE

% --- Parametros antenas ---
% Polarizacion vertical
G_max=34.5; % dB
g_max=10^(G_max/10);
G_4_deg=G_max-17;
g_4_deg=10^(G_4_deg/10);


% --- Parametros equipos---
MTBF=250000; % h
MTTR=16; % h


% -- Parametros ruido ---
Lt=0.7; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);
G_LNA=17;
g_LNA=10^(G_LNA/10);
F_LNA=3;
f_LNA=10^(F_LNA/10);
T_LNA=To*(f_LNA-1);
L_mez=8.5;
l_mez=10^(L_mez/10);
T_mez=To*(l_mez-1);
L_filtro=3.5;
l_filtro=10^(L_filtro/10);
T_filtro=To*(l_filtro-1);

F_CAG=10;
f_CAG=10^(F_CAG/10);
T_CAG=To*(f_CAG-1);



Rb=152.52e6; % bps
M=8;
degradacion=2.5;
b_n=Rb/log2(M);
CNR_min=25;
CNR_real=CNR_min+degradacion;


% --- Parametros transmisor ---
f=6e9; % Hz
lambda=c/f; % m
Ptx=18; % dBm
ptx=10^(Ptx/10);

% --- Parametros desvanecimiento ---
% CAG
k_g=0.0004878;
alfa=1.5728;

T_eq=To/lt+T_t/lt+T_LNA+T_mez/g_LNA+T_filtro*l_mez/g_LNA+T_CAG*l_filtro*l_mez/g_LNA
n_eq=K_B*b_n*T_eq; % W
N_eq=10*log10(n_eq)+30 % dBm
TH=CNR_real+N_eq % dBm
Prx=TH;
prx=10^(Prx/10);
S_ef=lambda^2*g_max/(4*pi)
densidad=prx*lt/(S_ef)
d=sqrt((ptx*g_max)/(densidad*lt*4*pi))

S_ef_4=lambda^2*g_4_deg/(4*pi)
densidad_4=prx/(S_ef_4/lt)
d_4=sqrt((ptx*g_max)/(densidad_4*lt*4*pi))

d_3=40e3; % m
q=0.002; % %

[R0_01,~,~,~,~] = itur_p0837_7_annex1(p,lat,lon,0)
[F0_01, F_q]=Calcular_desvanecimiento_terrenal(f, d_3, R0_01, k_g, alfa, q)
MD=F_q;
[XPD_U]=Calcular_despolarizacion_terrenal(f, F_q)
XPD=30
[Lbf, Latm]=Calcular_Lb_std(lambda, d, f)
Lb=Lbf
Prx_p=Ptx-Lt+G_max-Lb-MD-XPD_U+G_max-XPD-Lt

