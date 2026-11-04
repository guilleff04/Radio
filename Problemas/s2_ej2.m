clear
clc

c=3e8; %m/s
f = 9*10^9;
lambda = c/f; %m
Rt = 6371e3; %m
Prx_min = -110;
G = 22;
Lt = 0;
Ptx = -15;

K = 4/3;
d = 25*10^3;
h_et1 = 15;
ee_et1 = 230;
h_et2 = 25;
ee_et2 = 270;
sigma_ee = 0.15;
sigma = 5;
epsilon_r = 70;
horizontal = 1;

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
[Lad_ref, Lad_dif_te] = Calcular_Lad_ref(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, sigma_ee, epsilon_r, sigma, horizontal)

Lb = Lbf + Latm + Lad_ref + Lad_dif_te;

%Para futuro hacer este código a parte
Prx = Ptx+G-Lb+G;
fprintf("Prx = %d dBW.\n", Prx);
fprintf("Prx_min = %d dBW.\n", Prx_min);






%Lb = 140.8133
%prx = -111.8133dBW
