%Despolarizacion con lluvia terrenal
clear all;clc;
%Datos: No hay perdidas ni por difraccion ni por reflexion
f=28.5e9; %Hz
pol='H'; %Polarizacion
G1=42.8; G2=G1-21; %dB
Lt=1;G_LNA=15;F_LNA=5;L_mezclador=8;G_amplificador=18;%dB
MTTR=104; MTBF=880000;% horas
PIRECN=10;PIRECMD=10;MD=PIRECN-PIRECMD;
Rb=40e6; degradacion=1.5; %dB
Lat=47.487542;Long=19.003292;

%a) Calcula la atenuacion máximo del mezclador para cumplir las condiciones de la CNR en condiciones
% de máximo desvanecimiento.
[Lbf, Latm] = Calcular_Lb_std(d_m, f_Hz);