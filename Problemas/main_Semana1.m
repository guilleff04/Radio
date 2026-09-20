clc;clear all;
f=15e9;d=34e3;Gant=20;Ptx=32;Lt=0.9;k=4/3;RT=6371000;
d1=[5.2e3,15e3,21e3];ee=[308,295,311];
ee_et1=287;ee_et2=294;het1=35;het2=30;
lambda=3e8/f;
[Laux, Lbf, Latm] = Calcular_Lb_std(d,f);
[Ldif, tipo_caso, c, v, R1, pico_ficticio, pendiente] = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, k);
tipo_caso,c,v,R1
Lb=Lbf+Latm+Ldif
PIRE=Ptx+Gant-Lt
Prx=PIRE-Lb+Gant-Lt

