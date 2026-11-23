%Ejercicio con Bullington por encima rayo +calculo Ptx CAG + calculo de PIRE en CN y CMD para ATPC
clear;clc;

%Datos del problema:
f=15e9;%Hz; 
TH=-82;%dBm
MD=20;%dB
G=25;
Lt=1.2;

d=35e3;%m
ee_et1=287;het1=35;ee_et2=294;het2=30;
d1=[4.5e3 14e3 26.2e3];%distancia obstáculos con respecto a E1 en metros
ee=[317 289 311];%Altura de los obstáculos en metros
pol='H';

%Determinar la Ptx si se utiliza un CAG como mecanismo de proteccion frente a desvanecimientos
[Lbf, Latm] = Calcular_Lb_std(d, f);
Ldif = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, 4/3);
Lb=Lbf + Latm + Lf; %dB,  Pérdidas básicas en CN
Ptx_CAG = TH + Lt - G + Lb - G +Lt; % dBm,  Ptx en CN para un CAG


%Si se utliza un ATPC como mecanismo de proteccion frente a desvanecimientos, determina PIRE en CN y PIRE CMD
PIRE_CN = TH + Lt - G + Lb; %PIRE en CN para un ATPC
PIRE_CMD = PIRE_CN + MD; %PIRE en CMD para un ATPC
