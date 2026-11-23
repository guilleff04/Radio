%Determinar potencia parásita y disponibilidad, usamos un CAG
clear ;clc;

%Datos: No existen pérdidas ni por difraccion ni por reflexion. Usamos un CAG
f=23e9; pol='V'; 
TH=-78;%dBm
Lt=1; %dB
XPDant=30;%dB
G=40.5 ;%dB
Lat=39.8628; Long=-4.0273;
d=25e3;%m
MTTR=4; MTBF=45e4; %horas
K=0.1284;alpha=0.9630;

%a)Determina la Ptx para cumplir U=0,03%
[Lbf, Latm] = Calcular_Lb_std(d, f);
[Rp,~,~,~,~] = itur_p0837_7_annex1(0.01,Lat,Long,0);
Lb=Lbf+Latm;

 U_eq = 2* (MTTR * 100) / (MTBF + MTTR);
 q=0.03-U_eq;
 Fq = desv_lluvia_terrenal(f, d, Rp, K, alpha, q);

 PrxCN=TH+Fq;%TH + MD

 Ptx=PrxCN+Lt-G+Lb-G+Lt;fprintf('Ptx= %.3f dBm\n',Ptx);

%b)Determina la potencia parásita en condiciones de máximo desvanecimiento
XPDll = despolarizacion_lluvia_terrenal(f, Fq);fprintf('XPDll=%.4f',XPDll);
PIRE=Ptx+G-Lt;
PrxCMD_parasita=PIRE-Lb-Fq-XPDll +G -XPDant-Lt;fprintf('Potencia Parásita: %.2f dBm', PrxCMD_parasita);