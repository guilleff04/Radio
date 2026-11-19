%Ejercicio 1: Sin perdidas de difraccion y CAG
clear all; clc;

lat=41.893364;
lon=12.493355;

f=6e9;
lambda = 3e8 / f; 
G_max=34.5;
MD=G_max;
Ptx=18;%dBm
Lt=0.7;
pol='V';

Rb_total=152.52e6;
M=8;
B = (Rb_total / log2(M));
degradacion=2.5;


MTTR=16;
MTBF=250000;
U_eq = 2* (MTTR * 100) ./ (MTBF + MTTR); 

lt=10^(Lt/10);
G_lna=17;
g_lna=10^(G_lna/10);
F_lna=3;
f_lna=10^(F_lna/10);
L_mezclador=8.5;
l_mezclador=10^(L_mezclador/10);
L_filtro=3.5;
l_filtro=10^(L_filtro/10);
G_cag=G_max;
g_cag=10^(G_cag/10);
F_cag=10;
f_cag=10^(F_cag/10);
To=290;
K_ruido=1.38e-23;
Tt=To*(lt-1);
T_lna=To*(f_lna-1);
T_mez=To*(l_mezclador-1);
T_filtro=To*(l_filtro-1);
T_cag=To*(f_cag-1);

%Distancia máxima
Teq=To/lt + (Tt/lt) + (T_lna) + (T_mez/g_lna) + (T_filtro*l_mezclador/g_lna) + (T_cag*l_mezclador*l_filtro/g_lna)
no=K_ruido*Teq*B %W
No=10*log10(no)+30 %dBm
CNR_min=25+degradacion;
TH=CNR_min+No
Lbf1=Ptx-Lt+G_max+G_max-Lt-TH
d1=sqrt(10^(Lbf1/10))*lambda/(4*pi)
%Distancia maxima con desvio de 4º
G_des=G_max-18.5
Lbf2=Ptx-Lt+G_des+G_des-Lt-TH
d2=sqrt(10^(Lbf2/10))*lambda/(4*pi)
[Rp,~,~,~,~] = itur_p0837_7_annex1(0.01,lat,lon,0);

%Potencia parásita en MD 0.002%, con G_max
d=40e3;
PrxCN=Ptx-Lt+G_max -Lb +G_max-Lt
PrxCMD_parasita=PrxCN-MD -30 +G_max - 30-Lt;
