%Determinar indisponibilidad a partir de Eb/En0
clear all;clc;
%Datos: No hay pérdidas por difracción ni por reflexión
f=23e9; d=30e3;
Gant=46.3; Lt=1;G_LNA=20;F_LNA=6;G_mezclador=10;F_mezclador=15;L_CAG=25;
Rb=271.25e6; MTTR=84; MTBF=255e3;
Lat=13.041643;long=77.039904;
PIRE=63;%dBm
EN=17.4;%dB
%Determina la indisponibilidad del radioenlace y la degradacion 