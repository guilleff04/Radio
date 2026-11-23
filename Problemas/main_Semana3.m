%Tierra Esférica con despejamiento negativo (c < 0) , gráficas y Campo en ET3
clc;clear;

%datos E1-E2
det1et2=21e3;het1=6;ee_et1=8;het2=3;ee_et2=10;Ptx1=8;%dBm
%Datos E3-E4
det3et4=24e3;het3=10;ee_et3=5;het4=15;ee_et4=6;Ptx2=6;%dBm
%Datos Generales
f=13e9;%Hz
Gmax=27;%dB
Lt=0.9;%dB
pol='V';


%Determinar la Prx1

[Lbf1, Latm1] = Calcular_Lb_std(det1et2, f);
[Ldif1, caso] = Calcular_Lreflexion(det1et2, f, het1, ee_et1, het2, ee_et2, 4/3, 0, 0, 0, pol);
Lad1=Latm1+Ldif1;%dB

Prx1=Ptx1 -Lt + Gmax-Lbf1-Lad1+Gmax-Lt;%dBm

%apartado b)
disp('Apartado b:');
disp('Ancho del Haz a 3 dB: 2°');
disp('SLL=0+53=53 dB');
disp('FBR=0+68=68 dB');
disp('XPD=0+30=30 dB');

%Determinar Erx3 por la señal transmitida por E1 , NO hay pérdidas por difracción

det1et3=sqrt(10e3^2+11.9e3^2);%m
Desapuntamiento=atand(10/11.9);% º
PIRE=Ptx1-30-Lt+Gmax-54; %dBW

[Lbf2, Latm2] = Calcular_Lb_std(det1et3, f);
Lad2=Latm2;%No sumamos Ldif

FLUJO=PIRE-20*log10(det1et3)-10*log10(4*pi)-Lad2;
E3=FLUJO+120+10*log10(120*pi);%dBu


