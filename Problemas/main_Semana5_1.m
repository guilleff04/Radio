%Ejercicio Atenuador Variable 
clear;clc;

%Datos del problema: Sin pérdidas de reflexión ni difracción
f=23e9; %Hz
d=18e3; %m
G=26;Lt=0.8; %dB
Ptx=10+30;%dBm
TH=-84;%dBm
pol='H';alpha=1.0214;k=0.1286;
MTTR=2;MTBF=20000; %Horas

%Tasa de indisponibilidad por lluvia(q)
[Lbf, Latm] = Calcular_Lb_std(d, f);
[Rp,~,~,~,~]=itur_p0837_7_annex1(0.01,40.1, -3.2,0);
Lb=Lbf + Latm; %Pérdidas básicas en CN

PrxCN=Ptx+G-Lt - Lb +G -Lt ; %dBm
MD=PrxCN- TH; %dB

q = q_terrenal(f, d, Rp, k, alpha, MD)
fprintf('Apartado a: \n q=%.5f \n',q);

%Utotal=0.05%, calcula MD
Utotal=0.05;U_eq = 2*(MTTR * 100) / (MTBF + MTTR);
q=Utotal-U_eq;
Fq=desv_lluvia_terrenal(f, d, Rp, k, alpha, q);
fprintf('apartado b: \n MD=%.2f',Fq);