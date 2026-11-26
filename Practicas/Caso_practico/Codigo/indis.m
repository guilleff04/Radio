%% --- INDISPONIBILIDAD POR VANOS CON RP Y Nº CANALES ---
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
d=[12.9e3; 14.8e3; 11.2e3]; % m
Lb=zeros(3,1);
Lbf=zeros(3,1);
Latm=zeros(3,1);
Prx_CN=zeros(3,1);
lat=[38.3990835; 38.49375; (38.5384+38.6391)/2];
lon=[-0.652186; (-0.7266-0.8524)/2; (-0.8524-0.8519)/2];

% --- Parametros antenas ---
% Polarizacion vertical
G_max=43.6; % dB

% --- Parametros indisponibilidad---
MTTR=24; % h
MTBF=20*365.25*24; % h
N_eq=4;
U=0.5;



% -- Parametros ruido ---
Lt=1.5; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);

TH=-62.5; % dBm



% --- Parametros transmisor ---
f=23e9; % Hz
lambda=c/f; % m
Ptx=11.5;

% --- Parametros desvanecimiento ---
% ATV
k_g=0.1286;
alfa=1.0214;
MD=zeros(3,1);
F_q=zeros(3,1);
F0_01=zeros(3,1);
R0_01=zeros(3,1);
q=zeros(3,1);

for i = 1 : length(MD)
    [Lbf(i), Latm(i)] = Calcular_Lb_std(lambda, d(i), f);
    Lb(i)=Lbf(i)+Latm(i)

    Prx_CN(i)=Ptx-Lt+G_max-Lb(i)+G_max-Lt;
    MD(i)=Prx_CN(i)-TH

    [R0_01(i),~,~,~,~] = itur_p0837_7_annex1(p,lat(i),lon(i),0);

    [F0_01(i), q1(i), q2(i)]=Calcular_desv_inverso_terrenal(f, d(i), R0_01(i), k_g, alfa, MD(i));
    q(i)=max(q1(i),q2(i))
end

U_lluvia = sum(q)
U_eq = N_eq*(MTTR/(MTTR+MTBF))*100
U_total = U_eq+U_lluvia