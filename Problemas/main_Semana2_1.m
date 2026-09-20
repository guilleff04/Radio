%Este ejercicio es de difraccion con obstaculos
clc;clear all;
f=10e9;K=4/3;d=28e3;Gant=23;Lt=1;5;E_dBu=70;
ee_et1=750;het1=25;ee_et2=830;het2=15;
ee=[775 790 807 815]; d1=[4.3e3 12.2e3 18e3 22.5e3];
[Lb, Lbf, Latm] = Calcular_Lb_std(d, f);
[Ldif, tipo_caso, c, v, R1, pico_ficticio, pendiente] = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K);
Lbf,Latm,Ldif,tipo_caso,c,v,R1
Lad=Ldif+Latm;
Lb=Lbf+Latm+Ldif;
[Prx, PIRE, Flujo, Sef] = Calcular_Prx(E_dBu, f, d, Gant, Lt, Lad)

