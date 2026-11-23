%Nos piden Prx a partir de Eo(dbu), 
% calculamos Ldif para varios picos, todos por debajo del rayo: Nos quedamos con el peor caso
clc;clear;

%Datos problema

f=10e9;%Hz
d=28e3;%m
Gant=23;%dB
g=10^(Gant/10);
Lt=1.5; %dB
lt=10^(Lt/10);
Eo=70; %dBu E=Eo-Lad

ee_et1=750;het1=25;ee_et2=830;het2=15;
ee=[775 790 807 815];
d1=[4.3e3 12.2e3 18e3 22.5e3];

%Calculamos lás pérdidas adicionales y de espacio libre en CN
[Lbf, Latm] = Calcular_Lb_std(d, f);
Ldif = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, 4/3);
Lad=Latm+Ldif;
%Calculamos la Prx_CN en et2
E=Eo-Lad; %dBu

% %Forma 1
% e=10^(E/20)*10^-6; %V/m
% flujo=e^2/(120*pi); %W/m^2
% lambda=3e8/f;
% Sef=lambda^2*g/(4*pi); %m^2
% prx=flujo*Sef/lt; %W
% Prx=10*log10(prx) %dBW

%Forma 2
Prx_CN = E + Gant - Lt - 20*log10(f/(10^6)) - 107.213+30; % dBm