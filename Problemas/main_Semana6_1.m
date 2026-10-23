%Determinar potencia parásita y disponibilidad, usamos un CAG
clear all;clc;
%Datos: No existen pérdidas ni por difraccion ni por reflexion. Usamos un CAG
f=23e9; pol='V'; TH=-78;%dBm
Lt=1; XPDant=30;G= ;
Lat=39.8628; Long=4.0273;
d=25e3;
MTTR=4; MTBF=45e4;
K=0.1284;alpha=0.9630;

%a)Determina la Ptx para cumplir U=0,03%
[Lbf, Latm] = Calcular_Lb_std(d, f);
[Rp,~,~,~,~] = itur_p0837_7_annex1(0.01,Lat,Long,0);


%b)Determina la potencia parásita en condiciones de máximo desvanecimiento
