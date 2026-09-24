clear
clc

f = 9*10^9;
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
do1 = [4.3*10^3; 12.2*10^3; 18*10^3; 22.5*10^3];
eeo = [775; 790; 807; 815];
sigma_ee = 0.15;
sigma = 5;
epsilon_r = 70;


Obst = 0;
horizontal = 1;

[Lb, Lbf, Lad_dif, Lad_atm] = Calcular_Lb(d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, sigma_ee, epsilon_r, sigma, horizontal, Obst);

%Para futuro hacer este código a parte
Prx = Ptx+G-Lb+G;
fprintf("Prx = %d dBW.\n", Prx);
fprintf("Prx_min = %d dBW.\n", Prx_min);






%Lb = 140.8133
%prx = -111.8133dBW
