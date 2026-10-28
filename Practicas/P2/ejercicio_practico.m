clc
clear

G_max=11.3; % dB
XPD=69.8856; % dB
%Pol horizontal no hay perdidas adicionales ni de terminales
G_15_grados=10.43; % dB
g_15_grados=10^(G_15_grados/10);
d=16e3; % m
ptx=23; %mW


densidad=ptx*g_15_grados/((4*pi*d^2)) %mW/m2

Densidad=-15; %dBm/m2
densidad=10^(Densidad/10) % mW/m2
G_10_grados=10.75-XPD; % dB
g_10_grados=10^(G_10_grados/10);
f=460e6; % Hz
c=3e8; % m/s
lambda=c/f; % m

S_ef=lambda^2*g_10_grados/(4*pi);
prx_bornes=densidad*S_ef % mW
Prx_bornes=10*log10(prx_bornes) % dBm
