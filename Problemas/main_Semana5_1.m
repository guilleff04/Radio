%Ejercicio Atenuador Variable , sin Pérdidas adicionales por reflexión, sin pérdidas por difracción.
clear all;clc;
f=23e9; %Hz
d=18e3; %m
G=26;Lt=0.8; %dB
Ptx=10+30;%dBm
TH=-84;%dBm
pol='H';alpha=1.0214;k=0.1286;
MTTR=2;MTBF=20000; %Horas
 %Lt son las pérdidas totales o en cada terminal?
%Tasa de indisponibilidad por lluvia(q)
[Lbf, Latm] = Calcular_Lb_std(d, f);

PIRECN=Ptx+G-Lt; disp(['PIRECN: ', num2str(PIRECN), ' dBm']);
Lb=Lbf + Latm; disp(['Lb: ', num2str(Lb), ' dB']);
PrxCN=PIRECN - Lb +G -Lt ; disp(['PrxCN: ', num2str(PrxCN), ' dBm']);

MD=PrxCN- TH; disp(['Margen de Desvanecimiento: ', num2str(MD), ' dB']);

[Rp,~,~,~,~]=itur_p0837_7_annex1(0.01,40.1, -3.2,0);

q = q_terrenal(f, d, Rp, k, alpha, MD); disp(['Tasa de indisponibilidad por lluvia a: ', num2str(q), ' %']);

%Utotal=0.05%, calcula MD
Utotal=0.05;U_eq = 2*(MTTR * 100) / (MTBF + MTTR);disp(['Indisponibilida %Indisponibilidad total por equipos: ', num2str(U_eq), ' %']);
q=Utotal-U_eq;disp(['Indisponibilidad por lluvia nueva: ', num2str(q), ' %']);
Fq=desv_lluvia_terrenal(f, d, Rp, k, alpha, q);disp(['Fq=MD: ', num2str(Fq), ' dB']);