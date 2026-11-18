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
d=[25e3; 7e3; 12e3]; % m
d_vanos=[25e3; 19e3]; % m
Lb=zeros(2,1);
Lbf=zeros(3,1);
Latm=zeros(3,1);
Prx=zeros(2,1);
lat=41.41316; % ºN
lon=141.03075; %ºE

% --- Parametros antenas ---
% Polarizacion vertical
G_max=34.6; % dB
% Repetidor pasivo
S_geo=1.5; % m2
etha=0.92;
alfa_rp=43; % º

% --- Parametros indisponibilidad---
MTTR=4; % h
MTBF=589900; % h
N_eq=4;
U=0.01;



% -- Parametros ruido ---
Lt=1; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);

Rb_info=155e6; % bps
M=64;
Rb=Rb_info*7/5; % bps
b_n=Rb/log2(M);
TH=-98; % dBm


% --- Parametros transmisor ---
f=18e9; % Hz
lambda=c/f; % m
Ptx=zeros(2,1);

% --- Parametros desvanecimiento ---
% ATV
k_g=0.07708;
alfa=1.0025;
MD=zeros(2,1);
F_q=zeros(2,1);
F0_01=zeros(2,1);
q=zeros(2,1);

% --- Parametros de canales ---
ZS1=30e6; % Hz
ZS2=25e6; % Hz
YS=75e6; % Hz
SC=55e6; % Hz
BW=19.7e9-17.7e9; % Hz

% --- Nº Canales disponibles ---
N=(BW-(ZS1+YS+ZS2))/(SC*2)+1; % Hz

% --- Vano 1 ---
[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
U_eq=N_eq*(MTTR/(MTBF+MTTR))*100;
q_total=U-U_eq;

for i = 1 : 2
    q(i)=q_total*d_vanos(i)/sum(d_vanos);
    [F0_01(i), F_q(i)]=Calcular_desvanecimiento_terrenal(f, d_vanos(i), R0_01, k_g, alfa, q(i));
    MD(i)=F_q(i);
    Prx(i)=TH+MD(i);
end

for i = 1 : 3
    [Lbf(i), Latm(i)] = Calcular_Lb_std(lambda, d(i), f);
end

Lb(1)=Lbf(1)+Latm(1);
grp=S_geo*cosd(alfa_rp/2)*(4*pi)/lambda^2;
Grp=10*log10(grp);
Ltrp=10*log10(1/etha);
Lrp=-Grp+Ltrp-Grp;
Lb(2)=Lbf(2)+Latm(2)+Lrp+Lbf(3)+Latm(3);

for i = 1 : 2
   Ptx(i)=Prx(i)-(-Lt+G_max-Lb(i)+G_max-Lt);
end

fprintf("-------------------------------------------------\n");
fprintf("Numero de canales máximo = %f\n", N);
fprintf("Indisponibilidad total, U = %f %%\n", U);
fprintf("Indisponibilidad equipos, U_eq = %f %%\n", U_eq);
fprintf("Indisponibilidad por lluvia total, q_total = %f %%\n", q_total);
fprintf("Indisponibilidad por lluvia vano 1, q (1) = %f %%\n", q(1));
fprintf("Indisponibilidad por lluvia vano 2, q (2) = %f %%\n", q(2));
fprintf("R0_01 = %f mm/h\n", R0_01);
fprintf("Desvanecimiento máximo el 0,01%% vano 1, F0_01 (1) = %f dB\n", F0_01(1));
fprintf("Desvanecimiento máximo el 0,01%% vano 2, F0_01 (2) = %f dB\n", F0_01(2));
fprintf("Maximo desvanecimiento vano 1, MD (1) = %f dB\n", MD(1));
fprintf("Maximo desvanecimiento vano 2, MD (2) = %f dB\n", MD(2));
fprintf("Umbral en el receptor, TH = %f dBm\n", TH);
fprintf("Potencia recibida vano 1, Prx (1) = %f dBm\n", Prx(1));
fprintf("Potencia recibida vano 2, Prx (2) = %f dBm\n", Prx(2));
fprintf("Perdidas en espacio libre elemento 1, Lbf (1) = %f dB\n", Lbf(1));
fprintf("Perdidas en espacio libre elemento 2, Lbf (2) = %f dB\n", Lbf(2));
fprintf("Perdidas en espacio libre elemento 3, Lbf (3) = %f dB\n", Lbf(3));
fprintf("Perdidas atmosfericas elemento 1, Latm (1) = %f dB\n", Latm(1));
fprintf("Perdidas atmosfericas elemento 2, Latm (2) = %f dB\n", Latm(2));
fprintf("Perdidas atmosfericas elemento 3, Latm (3) = %f dB\n", Latm(3));
fprintf("Perddas en los terminales de repetidor pasivo, Ltrp = %f dB\n", Ltrp);
fprintf("Ganancia de la antena del repetidor pasivo, Grp = %f dB\n", Grp);
fprintf("Perdidas del repetidor pasivo, Lrp = %f dB\n", Lrp);
fprintf("Perdidas totales vano 1, Lb (1) = %f dB\n", Lb(1));
fprintf("Perdidas totales vano 2, Lb (2) = %f dB\n", Lb(2));
fprintf("Potencia transmitida vano 1, Ptx (1) = %f dBm\n", Ptx(1));
fprintf("Potencia transmitida vano 2, Ptx (2) = %f dBm\n", Ptx(2));
fprintf("-------------------------------------------------\n");