%CAG radioenlace satelital
clear all;clc;
f=21e9; %Hz
d=37843.3e3; %m
eet1=348;het1=20;pol='H';k=0.1032;alpha=1.0447; 
h1=eet1+het1; %m
ho=2.1;%km
theta_deg=30.4; %grados
MTBF=[20*365.25*24 20*365.25*24 ];MTTR=[10 10];%h

%Calcula MD para q=0.1% teniendo un cag

[Rp,~,~,~,~] = itur_p0837_7_annex1(0.01,43.4,-11.25,0);
Fq = desv_lluvia_espacial(f, Rp, k, alpha, 0.1, theta_deg, h1, 43.4, 2.1);
disp(['Fq=MD= ', num2str(Fq), ' dB']);

%determinar el objetivo de disponibilidad del radioenlace si el CAG tiene un MD=8.5 dB
Fq=8.5;
q = q_espacial(f, Rp, k, alpha, Fq, theta_deg, h1, 43.4, ho);
[U_total, U_equipos] = calidad_disponibilidad(MTTR, MTBF, q);    
