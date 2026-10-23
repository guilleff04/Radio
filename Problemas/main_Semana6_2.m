%Primer ejercicio de ruido y CNR. El mecanismo de proteccion es un CAG
clear all;clc;
%Datos: No hay  difraccion
f=38e9;K=4/3;
d=7e4; G=34;Lt=0.7;
lat=43.093333;lon=-1.651122;
ee_et1=40;het1=20;ee_et2=85;het2=10;
Ptx=26;%dBm
epsilon_r=15;sigma=0.01;sigma_ee=0.01;pol='V';

Rb=256e6;
G_ampli=20;F_ampli=3;L1=10;L2=8;G_CAG=30;F_CAG=6;
T0=290;K_ruido= 0;

%a) Determinar la potencia umbral del enlace segun el diseño
[Lbf, Latm] = Calcular_Lb_std(d, f);
[Lreflex, caso] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, K, epsilon_r, sigma, sigma_ee, pol);

%b)Determinar la CNR a la salida de la antena(CNRA), a la salida de los terminales(CNRB) 
% y a la entrada del demulador(CNRx)
