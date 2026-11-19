clear all;clc
%Datos
f=23e9;
K=4/3;
K_ruido=1.38e-23;To=290;
Lt=1.5;%Pérdidas en los terminales en dB
G_max=23;%ganancia maxima de la antena en dB
pol='H';%polarización de la antena

ee_et1=180;het1=35;ee_et2=290;het2=10;
d=21e3; %Distancia entre estaciones terminales en metros
d1=[4e3 14e3 19e3];%Distancia obstáculos con respecto a E1 en metros
ee=[233 267 286];%Altura obstáculos en metros

%Apartado a) Calcular el flujo recibido en Polarizacion Horizontal si Ptx=32dBm, desapuntamiento de 4º
Ptx=32-30;%dBW
G=14;%dB
[Lb,Latm]=Calcular_Lb_std(d,f);
Ldif = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K);
Prx=Ptx-30-Lt+G-Lb-Latm-Ldif; fprintf("Potencia recibida en ET2 : %.2f dBW\n",Prx);
Flujo=Ptx-Lt+G-10*log10(4*pi*d^2) -Latm - Ldif; fprintf("Flujo recibido en ET2 : %.2f dBW/m^2\n",Flujo);
%b)Si se transmite un Rb total de 60 Mbps,16QAM, factor de rollet=0,3, Determina el
%umbral necesario a la salida de los terminales para cumplir con una CNR=17dB
% (incluye la degradación del filtro)
%Ancho de banda de ruido
Rb_total=60e6;
M=16;
Bn=(Rb_total/log2(M));
%Parámetros de la cadena receptora
lt2=10^(2/10);
g_LNA = 10^(14/10);  f_LNA = 10^(4/10);
g_Mz  = 10^(8/10);   f_Mz  = 10^(10/10);
l_Att = 10^(18/10); 
% Temperaturas equivalentes individuales de cada bloque
T_t=To*(lt2-1); % ºK
T_LNA = To * (f_LNA - 1);
T_Mz  = To * (f_Mz - 1);
T_Att = To * (l_Att - 1);
%Temperatura equivalente total de la cadena receptora
T_eq = To/lt2+ T_t/lt2+ T_LNA + (T_Mz / g_LNA) + (T_Att / (g_LNA * g_Mz));


%Ruido y umbral
no=K_ruido*T_eq*Bn; %W
No=10*log10(no)+30;%dBm
CNR_terminales=17;%dB
Umbral_terminales=No+CNR_terminales; fprintf("Umbral necesario a la salida de los terminales : %.2f dBm\n",Umbral_terminales);