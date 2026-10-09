clear
clc

c=3e8; % m/s
f=23e9; % Hz
lambda=c/f; % m
d=18e3; % m
G_max=26; % dBi
Lt=0.8; % dB
Ptx=40; % dBm
lat=40.1; % ºN
lon=-3.2; % ºE -> Oeste
TH=-84; %dBm
MTTR=2; %h
MTBF=2e4; %h
p=0.01;

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb = Lbf + Latm; % dB
MD=Ptx-Lt+G_max-Lb+G_max-Lt-TH; % Margen dinámico
fprintf("MD = %d dB \n", MD);

[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(p,lat,lon, 0);
k_g=0.1286;
alfa=1.0214;
q=0; %Valor sin valor
[F0_01, ~]=Calcular_desvanecimiento_terrenal(f, d, R0_01, k_g, alfa, q);
C0 = 3.1158;
C1 = 0.0224;
C2 = 1.5088;
C3 = 0.3421;
F_q=MD;

q1=10^((-C2+sqrt(C2^2-4*C3*log10(F_q/(F0_01*C1))))/(2*C3));
fprintf("q1 = %d  \n", q1);
q2=10^((-C2-sqrt(C2^2-4*C3*log10(F_q/(F0_01*C1))))/(2*C3));
fprintf("q2 = %d  \n", q2);

U_eq = (MTTR/(MTTR+MTBF)*100)*2; % Indisponibilidad de equipo
fprintf("U_eq = %d  \n", U_eq);
q = 0.05-U_eq;  % Podemos permitirnos solo el 0.05% y una parte se la lleva ya el U_eq
[F0_01, F_q]=Calcular_desvanecimiento_terrenal(f, d, R0_01, k_g, alfa, q);
fprintf("MD = Fq = %d dB \n", F_q);
