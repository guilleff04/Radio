%Ejercicio con Bullington +calculo Ptx CAG + calculo de PIRE en CN y CMD para ATPC
clear all;clc;
K=4/3;
f=15e9;%Hz; 
ee_et1=287;het1=35;ee_et2=294;het2=30;
d=35e3;G=25;Lt=1.2;pol='H';MD=20;
Prxmin=-82;%dBm

d1=[4.5e3 14e3 26.2e3];%distancia obstáculos con respecto a E1 en metros
ee=[317 289 311];%Altura de los obstáculos en metros

%Determinar la Ptx si se utiliza un CAG como mecanismo de proteccion frente a desvanecimientos
[Lbf, Latm] = Calcular_Lb_std(d, f);
Lad = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K);
Lb=Lbf + Latm + Lad; %Pérdidas básicas en CN
disp(['>> Pérdidas básicas en CN (Lb) = ', num2str(Lb), ' dB']);
Ptx_CAG = Prxmin + Lt - G + Lb+ MD - G +Lt; %Ptx en CN para un CAG
disp(['>> Ptx en CN para un CAG = ', num2str(Ptx_CAG), ' dBm']);

%Si se utliza un ATPC como mecanismo de proteccion frente a desvanecimientos, determina PIRE en CN y PIRE CMD
PIRE_CN = Prxmin + Lt - G + Lb; %PIRE en CN para un ATPC
PIRE_CMD = PIRE_CN + MD; %PIRE en CMD para un ATPC
disp(['>> PIRE en CN para un ATPC = ', num2str(PIRE_CN), ' dBm']);
disp(['>> PIRE en CMD para un ATPC = ', num2str(PIRE_CMD), ' dBm']);
