clc
clear

G_max=11.3; % dB
XPD=69.8856; % dB
%Pol horizontal no hay perdidas adicionales ni de terminales
G_15_grados=10.43; % dB
g_15_grados=10^(G_15_grados/10);
d=16e3; % m
ptx=23; %mW


densidad=ptx*g_15_grados/((4*pi*d^2)); %mW/m2
fprintf("-------------------------------------------------\n");
fprintf(" --- Azimut 0 deg, Elevacion 15 deg ---\n");
fprintf("Densidad de potencia = %d W/m2\n\n", densidad);

Densidad=-15; %dBm/m2
densidad=10^(Densidad/10); % mW/m2
G_10_grados=10.75-XPD; % dB
g_10_grados=10^(G_10_grados/10);
f=460e6; % Hz
c=3e8; % m/s
lambda=c/f; % m

S_ef=lambda^2*g_10_grados/(4*pi);
prx_bornes=densidad*S_ef; % mW
Prx_bornes=10*log10(prx_bornes); % dBm


fprintf(" --- Azimut 10 deg, Elevacion 0 deg ---\n");
fprintf("Densidad de potencia = %d W/m2\n", densidad);
fprintf("XPD = %f dB\n", XPD);
fprintf("Ganancia antena 10 grados = %f dB\n", G_10_grados);
fprintf("Superficie efectiva = %d m2\n", S_ef);
fprintf("Potencia en bornes de la antena receptora = %d mW\n", prx_bornes);
fprintf("Potencia en bornes de la antena receptora = %f dBm\n", Prx_bornes);
fprintf("-------------------------------------------------\n");
