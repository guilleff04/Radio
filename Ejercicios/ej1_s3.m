
clear
clc

f = 13e9; %Hz
c = 3e8; %m/s
lambda = c/f; %m
d = 21e3; %m
K = 4/3;
Rt = 6371e3; %m
h_et1 = 6; %m
ee_et1 = 8; %m
h_et2 = 3; %m
ee_et2 = 10; %m
sigma_ee = 0.5; %m
epsilon_r = 15; 
sigma = 0.005; %S/m
horizontal = 0; %polarización vertical

Ptx = 8; %dBm
G1 = 27-50; %dB
G2 = 27-53; %dB
Lt = 0.9; %dB

[Lbf, Lad_atm] = Calcular_Lb_std(lambda, d, f);
[Lad_ref, Lad_dif_te] = Calcular_Lad_ref(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, sigma_ee, epsilon_r, sigma, horizontal)

Lb = Lbf + Lad_atm + Lad_ref + Lad_dif_te;

Prx_et2 = Ptx-Lt+G1-Lb+G2-Lt; %dBm

d_1_3 = sqrt((11.9e3)^2+(10e3)^2) %m
[Lbf_p, Lad_atm_p] = Calcular_Lb_std(lambda, d_1_3, f);

phi_1 = atand(10e3/11.9e3) %rad
phi_2 = atand(11.9e3/10e3) %rad

G1_p = 27-54; %dB
G3 = 27-54; %dB
Prx_et3 = Ptx-Lt+G1_p-Lb+G3-Lt %dBm

%%Resultados y anotaciones
%E1-E2 y E3-E4 máxima ganancia, cambiar ángulo E1-E3
%d1_2 = 21km
%Prx2 = Ptx-Lt+G1-Lbf-Lad_at-Lad+G2-Lt 
%Lbf=141.165
%Lad_atm=0.4709
%dmax=30.284e3
%p=2.128e4
%phi=1.5338
%d1=10.763e3
%d2=10.237e3
%h1'=7.1819 
%h2'=6.8313
%angulo=0.6673 mrad
%angulo_lim=0.7451 mrad
%a=4.0847e6
%beta=1
%X=4.2277
%Y1=4.6354
%Y2=4.3043
%F(X)=-62.7808
%G(Y1)=22.35
%G(Y2)=20.9762
%met1et2=-1.6695e-5
%c=-7.0022
%R1=11.0035
%v=-0.8999
%Lad_dif_te=0
%Lb=141.6359
%Prx2=-81.4359 dBm
%AH3dB=1º porque le apetece
%SLL=8
%FBR=68
%XPD=30