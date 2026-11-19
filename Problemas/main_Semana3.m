clc;clear all;

%datos E1-E2
det1et2=21e3;het1=6;ee_et1=8;het2=3;ee_et2=10;Ptx1=8;%dBm
%Datos E3-E4
det3et4=24e3;het3=10;ee_et3=5;het4=15;ee_et4=6;Ptx2=6;%dBm
%Datos Generales
f=13e9;%Hz
Gmax=27;%dB
Lt=0.9;%dB
pol='V';
K=4/3;

%Apartado a) Determinar la Prx1
[Lbf1, Latm1] = Calcular_Lb_std(det1et2, f);
[Lad, caso] = Calcular_Lreflexion(det1et2, f, het1, ee_et1, het2, ee_et2, K, 0, 0, 0, pol);
PIRE=Ptx1 -Lt + Gmax; disp(['PIRE1: ' num2str(PIRE) ' dBm']);
Lad=Lad+Latm1;disp(['Lad=Lad+Latm1= ' num2str(Lad) ' dB']);
Prx1=PIRE-Lbf1-Lad+Gmax-Lt;disp(['Prx1: ' num2str(Prx1) ' dBm']);

%apartado b)
disp('Ancho del Haz a 3 dB: 2°');
disp('SLL=0+53=53 dB');
disp('FBR=0+68=68 dB');
disp('XPD=0+30=30 dB');

%Apartado c) Determinar Erx3 por la señal transmitida por E1 
%REVISAR APARTADO C, ESTA MAL LA E3
det1et3=sqrt(10e3^2+11.9e3^2); disp(['det1et3: ' num2str(det1et3) ' m']);
Desapuntamiento=atan(10/11.9); disp(['Desapuntamiento: ' num2str(Desapuntamiento*180/pi) '°']);
PIRE2=Ptx1-30-Lt+Gmax-54; disp(['PIRE2: ' num2str(PIRE2) ' dBW']);

%E3=PIRE2-10*log10(det1et3)+10*log10(120*pi)-Lad; disp(['E3: ' num2str(E3) ' dBV/m']);
[Lbf2, Latm2] = Calcular_Lb_std(det1et3, f);
pire2=10^(PIRE2/10); 
latm=10^(Latm2/10);
e3=sqrt(120*pi*pire2/(4*pi*det1et3^2*latm));
e3_uV=e3*10^6
E3=20*log10(e3_uV); disp(['E3: ' num2str(E3) ' dBu/m']);

