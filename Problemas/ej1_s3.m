
clear
clc

f = 13e9; %Hz
c = 3e8; %m/s
lambda = c/f; %m
d = 19.77e3; %m
K = 4/3;
Rt = 6371e3; %m
h_et1 = 6; %m
ee_et1 = 8; %m
h_et2 = 3; %m
ee_et2 = 10; %m
do1 = 0; %m
eeo = 0; %m
sigma_ee = 0.5; %m
epsilon_r = 15; 
sigma = 0.005; %S/m
horizontal = 0; %polarización vertical
Obst = 0; %sin obstáculo

Ptx = 8; %dBm
G1 = 27-50; %dB
G2 = 27-53; %dB
Lt = 0.9; %dB

[Lad, Lad_dif, Lad_ref, Lad_atm, Lbf] = Calcular_Lad(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, sigma_ee, epsilon_r, sigma, horizontal, Obst);

Prx_et2 = Ptx-Lt+G1-Lbf-Lad+G2-Lt %dBm

d_1_3 = sqrt((11.9e3)^2+(10e3)^2) %m
[Lbf_p, Lad_atm_p] = Calcular_Lb_std(lambda, d_1_3, f);

phi_1 = atand(10e3/11.9e3) %rad
phi_2 = atand(11.9e3/10e3) %rad

G1_p = 27-54; %dB
G3 = 27-54; %dB
Prx_et3 = Ptx-Lt+G1_p-Lbf-Lad_atm+G3-Lt-Lad %dBm