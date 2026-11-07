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
lat=41.0504; % ºN
lon=-5.3843; % ºO
d_et2=[15e3; 13e3; 16e3]; % m
d_et3=[15e3; 14.5e3; 13.2e3]; % m
Lbf=zeros(3,1);
Latm=zeros(3,1);

% --- Parametros antenas ---
% Polarizacion vertical
G_max=33.4; % dB
% Repetidor pasivo
S_geo=1; % m2
etha=0.9;
alfa_rp=119; % º

% --- Parametros indisponibilidad---
MTTR=6; % h
MTBF=42850; % h
MD=48; % dB
N_eq=5;



% -- Parametros ruido ---
Lt=1.8; % dB
lt=10^(Lt/10);
T_t=To*(lt-1);
F=6; % dB
f=10^(F/10);
T_rx=To*(f-1);

Rb_info=155e6; % bps
Eb_No_min=15; % dB
degradacion=1.2; % dB
Eb_No_real=Eb_No_min+degradacion; % dB


% --- Parametros transmisor ---
f=38e9; % Hz
lambda=c/f; % m

% --- Parametros desvanecimiento ---
% ATV
k_g_v=0.3844;
alfa_v=0.8552;
k_g_h=0.4001;
alfa_h=0.8816;
F0_01=zeros(3,1);
q1=zeros(3,1);
q2=zeros(3,1);
q=zeros(3,1);

% --- Disponibilidad en el enlace con más vanos (principal) ---
F_q=MD;
[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
[F0_01(1), q1(1), q2(1)]=Calcular_desv_inverso_terrenal(f, d_et2(1), R0_01, k_g_h, alfa_h, F_q);
[F0_01(2), q1(2), q2(2)]=Calcular_desv_inverso_terrenal(f, d_et2(2), R0_01, k_g_v, alfa_v, F_q);
[F0_01(3), q1(3), q2(3)]=Calcular_desv_inverso_terrenal(f, d_et2(3), R0_01, k_g_h, alfa_h, F_q);

for i = 1 : 3
    q(i)=max(q1(i), q2(i));
end

U_eq=N_eq*(MTTR/(MTBF+MTTR))*100;
U=U_eq+sum(q);

% --- Potencia transmitida Et3 ---
T_eq=To/lt+T_t/lt+T_rx;
no_dem=K_B*T_eq; % W
No_dem=10*log10(no_dem)+30; % dBm
TH_dem=Eb_No_real+10*log10(Rb_info)+No_dem; % dBm
for i = 1 : 3
    [Lbf(i), Latm(i)] = Calcular_Lb_std(lambda, d_et3(i), f);
end
grp=S_geo*cosd(alfa_rp/2)*(4*pi)/lambda^2;
Grp=10*log10(grp);
Ltrp=10*log10(1/etha);
Lrp=-Grp+Ltrp-Grp;
Lb_Et3=Lbf(2)+Latm(2)+Lbf(3)+Latm(3)+Lrp; % dB
G_CAG=MD;
PIRE=TH_dem-(-Lb_Et3+G_max-Lt+G_CAG); % dBm

fprintf("-------------------------------------------------\n");
fprintf("--- Apartado a) ---\n");
fprintf("Maximo desvanecimiento, MD  = %f dB\n", MD);
fprintf("R0_01 = %f mm/h\n", R0_01);
fprintf("Desvanecimiento máximo el 0,01%% vano 1, F0_01 (1) = %f dB\n", F0_01(1));
fprintf("Desvanecimiento máximo el 0,01%% vano 2, F0_01 (2) = %f dB\n", F0_01(2));
fprintf("Desvanecimiento máximo el 0,01%% vano 3, F0_01 (3) = %f dB\n", F0_01(3));
fprintf("Indisponibilidad por lluvia vano 1, q (1) = %f %%\n", q(1));
fprintf("Indisponibilidad por lluvia vano 2, q (2) = %f %%\n", q(2));
fprintf("Indisponibilidad por lluvia vano 3, q (3) = %f %%\n", q(3));
fprintf("Indisponibilidad por lluvia total, q_total = %f %%\n", sum(q));
fprintf("Indisponibilidad equipos, U_eq = %f %%\n", U_eq);
fprintf("Indisponibilidad total, U = %f %%\n", U);


fprintf("--- Apartado b) ---\n");
fprintf("Temperatura equivalente a la entrada del demodulador = %f K\n", T_eq);
fprintf("Ruido a la entrada del demodulador, no = %d W\n", no_dem);
fprintf("Ruido a la entrada del demodulador, No = %f dBm\n", No_dem);
fprintf("Eb/No_min = %f dB\n", Eb_No_min);
fprintf("Eb/No_real = %f dB\n", Eb_No_real);
fprintf("Umbral a la entrada del demodulador, TH = %f dBm\n", TH_dem);
fprintf("--- Elemento 1 (Vano 1) no necesario para el cálculo ---\n");
fprintf("Perdidas en espacio libre elemento 2, Lbf (2) = %f dB\n", Lbf(2));
fprintf("Perdidas en espacio libre elemento 3, Lbf (3) = %f dB\n", Lbf(3));
fprintf("Perdidas atmosfericas elemento 2, Latm (2) = %f dB\n", Latm(2));
fprintf("Perdidas atmosfericas elemento 3, Latm (3) = %f dB\n", Latm(3));
fprintf("Perddas en los terminales de repetidor pasivo, Ltrp = %f dB\n", Ltrp);
fprintf("Ganancia de la antena del repetidor pasivo, Grp = %f dB\n", Grp);
fprintf("Perdidas del repetidor pasivo, Lrp = %f dB\n", Lrp);
fprintf("Perdidas totales vano 2, Lb = %f dB\n", Lb_Et3);
fprintf("Potencia isotropica radiada equivalente, PIRE = %f dBm\n", PIRE);
fprintf("-------------------------------------------------\n");