clear
clc

% Calcular Ptx con CAG y con Ptx variable

f=15e9; %Hz
c=3e8; %m/s
lambda=c/f; %m
Rt=6371e3; %m
K=4/3;

h_et1=35; %m
ee_et1=287; %m
h_et2=30; %m
ee_et2=294; %m
d=35e3; %m
G_max=25; %dBi
Lt=1.2; %dB
MD=20; %dB
TH=-82; %dBm

do1=[4.5e3; 14e3; 26.2e3]; %m
eeo=[317; 289; 311]; %m

Uni=0;

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
[Lad_dif] = Calcular_Lad_dif(lambda, Rt, d, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, Uni);

Lb = Lbf + Latm + Lad_dif;

PIRE=TH+Lt-G_max+Lb
Ptx = PIRE+Lt-G_max;  %La Ptx cuando tenemos CAG es la Ptx como si fueran CN
fprintf("Ptx_CAG = %.4f dBm.\n", Ptx);

PIRE_CN = TH+Lt-G_max+Lb;
PIRE_CMD = TH+MD+Lt-G_max+Lb;
fprintf("PIRE_CN = %d dBm.\n", PIRE_CN);
fprintf("PIRE_CMD = %d dBm.\n", PIRE_CMD);

