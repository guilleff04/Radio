%Este ejercicio es de difraccion con obstaculos
clc;clear all;
f=1.8e9;K=0.1;d=15.59e3;Gant=14;Lt=1;
ee_et1=783.5;het1=15;ee_et2=782.6;het2=23;
ee=[788.68 798.325 788.147]; d1=[8.9e3 9.9e3 10.55e3];

[Lbf, Latm] = Calcular_Lb_std(d, f);


Ldif = Calcular_Bullington(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K);
