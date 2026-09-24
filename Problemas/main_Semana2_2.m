%Calcular reflexion
clc;clear all;
d=25e3;f=9e9;K=4/3;Gant=22;Lt=0;
Prx_min=-80;Ptx=-15+30;%dBm
ee_et1=230;het1=15;ee_et2=270;het2=25;
epsilon_r=70;sigma=5;sigma_ee=0.15;pol='H';
[Lbf, Latm] = Calcular_Lb_std(d, f)
[Lreflexion, caso, intermedios] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, K, epsilon_r, sigma, sigma_ee, pol)
Lad=Latm+Lreflexion;
[Prx, PIRE, Lbf, Lb] = Calcular_Prx_Ptx(Ptx, Lt, Gant, d, f, Lad, Gant, Lt)
