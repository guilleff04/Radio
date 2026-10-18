clear
clc

c=3e8; % m/s
f=21e9; % Hz
lambda=c/f; % m
K=4/3;
Rt=earthRadius('m');
d=37849.3e3; % m
G_max=26; % dBi
Lt=0.8; % dB
Ptx=40; % dBm
lat=43.4; % ºN
lon=-11.25; % ºE -> Oeste
ee=348;  %m
h=20; % m
theta=30.4; % º
TH=-84; % dBm
MTTR=10; % h
MTBF=20*365.25*24; % h
p=0.01;
q=0.1;
h_r=2.46; % km

[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
k_g = 0.1032;
alfa = 1.0447;
h_nm = (h+ee)*10^(-3);
[F0_01, F_q]=Calcular_desvanecimiento_espacial(f, K, Rt, R0_01, k_g, alfa, h_r, h_nm, theta, lat, q)

MD = F_q;
fprintf("MD = %d dB\n", MD);

MD = 8.5;

F_q = MD;

[F0_01, q1, q2]=Calcular_desv_inverso_espacial(f, K, Rt, R0_01, k_g, alfa, h_r, h_nm, theta, lat, F_q)

U_eq = 2*(MTTR/(MTTR+MTBF)*100); % Indisponibilidad de equipos
fprintf("U_eq = %f  \n", U_eq);

U = U_eq+q1;
fprintf("U = %f \n", U);

