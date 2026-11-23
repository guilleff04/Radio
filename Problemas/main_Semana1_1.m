%Calcular flujo, distancia entre estaciones, Ptx y Lbf
clear;clc;

%Datos del problema
f=9e9;%Hz
Ptx=24;%dBm
Lt=0.8+0.4;%dB
G_ant=25;%dB
e=0.021;%V/m , campo generado por et1 en et2

%Apartado a: Flujo generado por et1 y recibido en et2
flujo=e^2/(120*pi); %W/m^2
FLUJO=10*log10(flujo); %dB
fprintf('flujo= %.2f dB',FLUJO);
%Apartado b: Distacia entre estaciones
PIRE=Ptx-30-Lt+G_ant;%dBW
pire=10^(PIRE/10);
d=sqrt(pire/(4*pi*flujo));
fprintf('d= %.2f m\n',d);

%Apartado c: Pérdidas básicas espacio libre
[Lbf, Latm] = Calcular_Lb_std(d, f);
fprintf('Lbf=%.2f dB',Lbf);