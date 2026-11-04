%% --- Calculo potencia recibida sabiendo campo recibido, y caluclo distancia del radioenlace ---   
clc
clear

% --- CONSTANTES ----
c=3e8; % m/s
Rt=earthRadius('m'); % m
K=4/3;
K_B=1.38e-23; % J/K
To=290; % ºK
p=0.01; % %

% --- Parametros radioenlace ---
e_et2=0.021; % V/m

% ---Parametros transmisor ---
f=9e9; % Hz
lambda=c/f; % m
Ptx=24; % dBm
ptx=10^(Ptx/10)*1e-3; % W
Lt=1.2; % dB
lt=10^(Lt/10);

% -- Parametros antenas ---
G_max=25; % dB
g_max=10^(G_max/10);

flujo=e_et2^2/(120*pi); % W/m^2
PIRE=Ptx-Lt+G_max; % dBm
pire=10^(PIRE/10)*1e-3; % W
d=sqrt(pire/flujo*4*pi)*1e-3; % km
S_ef=lambda^2*g_max/(4*pi); % m2
prx=(flujo*S_ef/lt)*1e3; % mW
Prx=10*log10(prx); % dBm
Lb=Ptx-Lt+G_max+G_max-Lt-Prx;

fprintf("-------------------------------------------------\n");
fprintf("Densidad de potencia generado por la ET1 en la ET2 = %d W/m2\n", flujo);
fprintf("Potencia transmitida = %f W\n", ptx);
fprintf("PIRE = %f dBm\n", PIRE);
fprintf("pire = %f W\n", pire);
fprintf("Distancia del radioenlace = %f km\n", d);
fprintf("Superficie efectiva de la entena = %f m2\n", S_ef);
fprintf("Potencia recibida = %d mW\n", prx);
fprintf("Potencia recibida = %f dBm\n", Prx);
fprintf("Perdidas basicas en espacio libre, Lbf = %f dB\n", Lb);
fprintf("-------------------------------------------------\n");
