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

% --- Parametros radioenlace ---
d=[15e3; 8e3; 12e3]; % m
Lb=zeros(3,1);
Lbf=zeros(3,1);
Latm=zeros(3,1);
Prx=zeros(3,1);

% --- Parametros antenas ---
% Polarizacion vertical
G_max=45; % dB

% --- Parametros equipos---
MTTR=40; % h
MTBF=2e6; % h
N_eq=5;


% -- Parametros ruido ---
Lt=1.1; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);
L_ATV=zeros(3,1);
F_rec=6; % dB
f_rec=10^(F_rec/10);
T_rx=To*(f_rec-1);
Rb_info=15e6; % bps
degradacion=1.5; % dB
Eb_No_min=15; % dB

% --- Parametros transmisor ---
f=52e9; % Hz
lambda=c/f; % m
PIRE=90; % dBm

% --- Parametros desvanecimiento ---
% ATV
R0_01=38; % mm/h
k_g=0.6901;
alfa=0.7783;
MD=zeros(3,1);
F_q=zeros(3,1);
F0_01=zeros(3,1);
q1=zeros(3,1);
q2=zeros(3,1);
q=zeros(3,1);

for i = 1 : 3
    [Lbf(i), Latm(i)] = Calcular_Lb_std(lambda, d(i), f);
    Lb(i)=Lbf(i)+Latm(i);
end

Eb_No_real = Eb_No_min+degradacion;
T_eq=To/lt+T_t/lt+T_rx;
no_dem=K_B*T_eq; % W
No_dem=10*log10(no_dem)+30; % dBm
TH_dem=Eb_No_real+10*log10(Rb_info)+No_dem; % dBm

for i = 1 : 3
    Prx(i)=PIRE-Lb(i)+G_max-Lt; % dBm
    L_ATV(i)=Prx(i)-TH_dem; % dB
    MD(i)=L_ATV(i);
    F_q(i)=MD(i);
    [F0_01(i), q1(i), q(i)]=Calcular_desv_inverso_terrenal(f, d(i), R0_01, k_g, alfa, F_q(i));
    q(i)=max(q1(i),q2(i));
end

U_eq=N_eq*(MTTR/(MTTR+MTBF))*100;
U=U_eq+sum(q);

fprintf("-------------------------------------------------\n");
fprintf(" --- Datos compartidos ---\n");
fprintf("Perdidas basicas, Lb = %f dB\n", Lb);
fprintf("Eb/No real = %f dB\n", Eb_No_real);
fprintf("Temperatura total equivalente = %f K\n", T_eq);
fprintf("Ruido a la entrada demodulador = %f dBm\n", No_dem);
fprintf("Umbral a la entrada del demodulador, TH_dem = %f dBm\n", TH_dem);
fprintf("-------------------------------------------------\n");

for i = 1 : 3
    fprintf(" --- Resultados Vano %d ---\n", i);
    fprintf("Atenuador variable, L_ATV(%d) = MD(%d) = %f dB\n", i, i, L_ATV(i));
    fprintf("Desvanecimiento al 0.01%%, F0_01(%d) = %f dB\n", i, F0_01(i));
    fprintf("Indisponibilidad por lluvia, q(%d) = %f %%\n", i, q(i));
    fprintf("-------------------------------------------------\n");
end

fprintf("-------------------------------------------------\n");
fprintf("--- Resultados radioenlace completo ---\n");
fprintf("Indisponibilidad lluvia total, q_total = %f %%\n", sum(q));
fprintf("Indisponibilidad equipos, U_eq = %f %%\n", U_eq);
fprintf("Indisponibilidad total, U = %f %%\n", U);
fprintf("-------------------------------------------------\n");

