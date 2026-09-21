clear
clc

f = 10*10^9;
E_et2 = 70;
G = 23;
Lt = 1.5;

K = 4/3;
d = 28*10^3;
h_et1 = 25;
ee_et1 = 750;
h_et2 = 15;
ee_et2 = 830;
do1 = [4.3*10^3; 12.2*10^3; 18*10^3; 22.5*10^3];
eeo = [775; 790; 807; 815];
sigma_ee = 0;
sigma = 0;
epsilon_r = 0;


Obst = 1;
horizontal = 1;

[Lbf, Lad_atm] = Calcular_Lb_std(d, f);

Lb = Calcular_Lb(d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, sigma_ee, epsilon_r, sigma, horizontal, Obst);


%Para futuro hacer este código a parte
c = 3e8;   
lambda = c/f;

pot_phi = ((10^(E_et2/20))^2)/(120*pi);
fprintf("Phi_W = %d dB[W/m2].\n", (10*log(pot_phi)));

S_ef = lambda^2*(10^(G/10))/(4*pi);
fprintf("S_ef = %d m2.\n", S_ef);

prx = pot_phi*S_ef/(10^(Lt/10));
fprintf("Prx = %d dBW.\n", (10*log(prx)));
