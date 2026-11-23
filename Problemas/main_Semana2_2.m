%Calcular reflexion y determinar Prx. La mín es -80 dBm para el demodulador
clc;clear;

%Datos del problema, No hay Lt
d=25e3;
f=9e9;
Gant=22;
Lt=0;
Prx_min=-80;
Ptx=-15+30;%dBm

ee_et1=230;het1=15;ee_et2=270;het2=25;
epsilon_r=70;
sigma=5;
sigma_ee=0.15;
pol='H';

%Calculamos las pérdidas Lbf, Lgas y Lreflexion
[Lbf, Latm] = Calcular_Lb_std(d, f);
[Lreflexion, caso] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, 4/3, epsilon_r, sigma, sigma_ee, pol);
Lad=Latm+Lreflexion;

%Calculamos Prx
Prx_CN=Ptx-Lt+Gant-Lbf-Lad+Gant-Lt;%dBm 
fprintf('Como Prx=%.2f dBm es mas pequeño que -80dBm , el demodulador no funcionará correctamente',Prx_CN);
