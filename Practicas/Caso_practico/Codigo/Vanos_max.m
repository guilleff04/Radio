%% --- INDISPONIBILIDAD POR VANOS ---
clc 
clear

% --- CONSTANTES ----
c=3e8; % m/s
Rt=earthRadius('m'); % m
K=4/3;
K_B=1.38e-23; % J/K
To=290; % ºK
p=0.01; % %

n=2; % Nº de vanos

% --- Parametros radioenlace ---
d=37.3e3/n; % m
Lb=zeros(n,1);
Lbf=zeros(n,1);
Latm=zeros(n,1);
Prx=zeros(n,1);
lat=38.349067;
lon=-0.652186;

% --- Parametros antenas ---
% Polarizacion horizontal
G_max=44.8; % dB

% --- Parametros equipos---
MTTR=24; % h
MTBF=20*365.25*24; % h

U_obj=0.5; % %



% -- Parametros ruido ---
Lt=1.5; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);

TH=-62.5; % dBm
M=256;
Rb_info=208.8e6; % bps

% --- Parametros transmisor ---
f=23e9; % Hz
lambda=c/f; % m
Ptx_max=11.5; % dBm restado ya lo que dice apartado 6 de la practica

% --- Parametros desvanecimiento ---
% ATV
k_g=0.1286;
alfa=1.0214;
MD=zeros(n,1);
F_q=zeros(n,1);

for i = 1 : n
    [R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
    [Lbf(i), Latm(i)] = Calcular_Lb_std(lambda, d, f);
    Lb(i)=Latm(i)+Lbf(i);
    Prx(i)=Ptx_max-Lt+G_max-Lb(i)+G_max-Lt
    MD(i)=Prx(i)-TH
    F_q(i)=MD(i);
    [F0_01(i), q1(i), q2(i)]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g, alfa, F_q(i));
    q(i)=max(q1(i),q2(i));
end
q_total=sum(q)
U_eq=2*n*MTTR/(MTTR+MTBF)*100
U_total=q_total+U_eq