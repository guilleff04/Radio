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

[Lb, Lbf, Lad_dif, Lad_atm] = Calcular_Lb(d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, sigma_ee, epsilon_r, sigma, horizontal, Obst);


%Para futuro hacer este código a parte
c = 3e8;   
lambda = c/f;

e_o = 1;
e_r = e_o/sqrt(10^((Lb-Lbf)/10));
pot_phi = (e_r^2)/(120*pi);
fprintf("Phi_W = %d dB[W/m2].\n", (10*log(pot_phi)));   %2.989e-9

S_ef = lambda^2*(10^(G/10))/(4*pi);
fprintf("S_ef = %d m2.\n", S_ef);   

prx = pot_phi*S_ef/(10^(Lt/10));
fprintf("Prx = %d dBW.\n", (10*log(prx)));  %-75.1945 dBm o -115.1945 dBW

%El campo recibido en espacio libre no es el E_et2, es un E_o, por lo que
%si que hay que tener en cuenta las perdidas
%Chequear e_o = 3.1623 uV/m viene de los 70dBu
%e_rx = e_0/sqrt(lad)