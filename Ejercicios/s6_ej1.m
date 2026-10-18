clear 
clc

c=3e8; % m/s
f=23e9; % HZ
lambda=c/f; % m

lat=39.8628; % º Norte
lon=-4.0273; % º Este-> Oeste

d=25e3; %m
Lt=1; % dB
TH=-78; % dBm
MTTR=4; % h
MTBF=450000; % h

XPD_ant=30; % dB
G_max=40.5; % dBi

k_g=0.1284; 
alfa=0.9630; 

U_eq = 2*MTTR/(MTBF+MTTR)*100; 
q = 0.03-U_eq;

[R0_01,P0,Rp_m,MT,T] = itur_p0837_7_annex1(0.01,lat,lon,0);

[F0_01, F_q]=Calcular_desvanecimiento_terrenal(f, d, R0_01, k_g, alfa, q);

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lb = Lbf+Latm;

Ptx = Lt-G_max+Lb-G_max+Lt+TH+F_q;
fprintf('Ptx = %f dBm\n', Ptx);

XPD_U=Calcular_despolarizacion_terrenal(f, F_q);

Prx_p = Ptx-Lt+G_max-Lb-F_q-XPD_U+G_max-XPD_ant-Lt;
fprintf('Prx_p = %f dBm\n', Prx_p);

