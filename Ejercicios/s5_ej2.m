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
h_r=2.1; % km

[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon,0);
k_g = 0.1032;
alfa = 1.0447;
h_nm = (h+ee)*10^(-3);
[F0_01, F_q]=Calcular_desvanecimiento_espacial(f, K, Rt, R0_01, k_g, alfa, h_r, h_nm, theta, lat, q);

MD = F_q;
fprintf("MD = %d dB\n", MD);

MD = 8.5;

[F0_01, ~]=Calcular_desvanecimiento_espacial(f, K, Rt, R0_01, k_g, alfa, h_r, h_nm, theta, lat, q);
F_q = MD;
aux1=0.655-0.095*log10(F0_01)+0.066;
aux2=log10(F_q)-1.09*log10(F0_01)+1.31;

q1=10^((-aux1+sqrt(aux1^2-4*0.33*aux2))/6.6);
fprintf("q1 = %d \n", q1);
q2=10^((-aux1-sqrt(aux1^2-4*0.33*aux2))/6.6);
fprintf("q2 = %d \n", q2);

U_eq = 2*(MTTR/(MTTR+MTBF)*100); % Indisponibilidad de equipos
fprintf("U_eq = %d  \n", U_eq);

U = U_eq+q1;
fprintf("U = %d \n", U);

