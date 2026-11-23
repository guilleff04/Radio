%Calcular LDif con un pico, Lbf, Lgas y Prx
clear;clc;
%Datos del problema
f=15e9;%Hz
lambda=3e8/f;
d=34e3;%m
Ptx=32;%dBm
Lt=0.9;%dB
Gant=20;%dB

d1=[5.2e3 15e3 21e3];ee=[308 295 311];
ee_et1=287;het1=35;ee_et2=294;het2=30;

%Apartado a: Calcular Ladicicnales
[Lbf, Latm] = Calcular_Lb_std(d, f);
 Ldif = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, 4/3);

 %Apartado b:Calcular la Prx
 Prx_CN=Ptx-Lt+Gant-Lbf-Latm-Ldif+Gant-Lt;
 fprintf('Prx_CN=%.2f dB',Prx_CN);

