if exist('viewer')
    close(viewer)
end
clear 
close all
clc

%% DATOS. Definimos las coordenadas de las estaciones en grados minutos y segundos
% Si la latitud o la longitud son negativas, se considera elsigno negativo
% tanto para los grados como para los minutos y segundos  
  lat_et1grados=38; 
  lat_et1minutos=26; 
  lat_et1segundos=56.83; 

  lon_et1grados=-0; 
  lon_et1minutos=-43; 
  lon_et1segundos=-35.63;

  lat_et2grados=38; 
  lat_et2minutos=32; 
  lat_et2segundos=18.25; 

  lon_et2grados=-0; 
  lon_et2minutos=-51; 
  lon_et2segundos=-8.48;



%% Convertimos las coordenadas a grados decimales
lat_et1=lat_et1grados+(lat_et1minutos/60)+(lat_et1segundos/3600); 
lon_et1=lon_et1grados+(lon_et1minutos/60)+(lon_et1segundos/3600); 
lat_et2=lat_et2grados+(lat_et2minutos/60)+(lat_et2segundos/3600);
lon_et2=lon_et2grados+(lon_et2minutos/60)+(lon_et2segundos/3600);


%% DATOS. Definimos los parametros de las estaciones 

Ptet1=11.5;%dBm
Ptet2=11.5;%dBm
Th=-62.5;%dBm
f=23e9; %Hz 
Get1=44.8; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet1=1.5; %dB
Get2=44.8; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet2=1.5; %dB
het2=15; %m
het1=15; %m

%% Generamos las estaciones 1 y 2 con todos sus parámetros

et1_m = txsite('Name','ET1',...
       'Latitude',lat_et1, ...
       'Longitude',lon_et1, ...
       'Antenna', 'isotropic', ...
       'AntennaAngle', 0, ...
       'AntennaHeight', het1, ...
       'SystemLoss', Ltet1, ...
       'TransmitterFrequency', f, ...
       'TransmitterPower', 10^((Ptet1+Get1-Ltet1)/10)*1e-3);
   
et2_m = rxsite('Name','ET2',...
       'Latitude',lat_et2, ...
       'Longitude',lon_et2, ...
       'Antenna','isotropic', ...
       'AntennaAngle', 0, ...
       'AntennaHeight', het2, ...
       'SystemLoss', Ltet2, ...
       'ReceiverSensitivity', Th);

%% Calculamos y representamos el perfil de nuestro radioenlace

[lats,lons] = sampleGreatCircle(et1_m, et2_m, 10);
rxaux = rxsite('Latitude',lats(1:end), 'Longitude',lons(1:end), 'Antenna', 'isotropic');
d1km = distance(et1_m,rxaux,'geodesic')/1000;
ee=elevation(rxaux);

%viewer = siteviewer;
%show(et1_m)
%show(et2_m)
%pd = propagationData(lats,lons,'cota',ee);
%plot(pd)

figure(1)
plot(d1km,ee,'k')
axis([0 d1km(end) min(ee)-100 max(ee)+100]);


%% Análisis Obstáculo redondeado:
K=4/3;
R=earthRadius('m');

lamda=3e8/f;
d1m=d1km*1000; %distancia de cada punto a et1 en m 
d2m=d1m(end)-d1m; %distancia de cada punto a et2 en m
d=d1m(end) %distancia entre et1 y et2 en m

% Cálculo de la flecha:
b=(d1m.*d2m)/(2*K*R); %flecha m
hold on
plot(d1km,ee+b,'g','LineWidth',2);

% Rayo directo:
met1et2=(het2+ee(end)-het1-ee(1))/d; %pendiente entre et1 y et2 en m/m
y=met1et2*d1m+het1+ee(1); %ecuacion del rayo que une et1 y et2 siguiendo la formulacion y=pendiente_tr*x+b en m
plot(d1km,y,'b','LineWidth',2);

% Primer radio de Fresnel:
R1=sqrt(lamda*((d1m.*d2m)./(d1m+d2m))); %primer radio de Fresnel m
plot(d1km,y+R1,'r','LineWidth',2);
plot(d1km,y-R1,'r','LineWidth',2);

condicion = -0.55*R1; % condición de despejamiento insuficiente  
plot(d1km,y+condicion,'m','LineWidth',2)

fprintf("ee1 = %d m.\n", ee(1));
fprintf("ee2 = %d m.\n", ee(end));