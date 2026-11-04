clear
clc

c = 3e8;   
f = 10*10^9;
lambda = c/f;
E_et2 = 70;
G = 23;
Lt = 1.5;
K = 4/3;
Rt = 6371*10^3;
d = 28*10^3;
h_et1 = 25;
ee_et1 = 750;
h_et2 = 15;
ee_et2 = 830;
do1 = [4.3*10^3; 12.2*10^3; 18*10^3; 22.5*10^3];
eeo = [775; 790; 807; 815];
Uni=0;

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
Lad_dif = Calcular_Lad_dif(lambda, Rt, d, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, Uni);

Lb = Lbf + Latm + Lad_dif;


e_o = 10^(70/20); % uV
fprintf("e_o= %d uV\n", e_o);
e_r = e_o/sqrt(10^((Lb-Lbf)/10));
fprintf("e_r= %f uV\n", e_r);
pot_phi = ((e_r/10^6)^2)/(120*pi);
fprintf("Phi_W = %d W/m2.\n", pot_phi);   %2.989e-9

S_ef = lambda^2*(10^(G/10))/(4*pi);
fprintf("S_ef = %f m2.\n", S_ef);   

prx = pot_phi*S_ef/(10^(Lt/10));
fprintf("Prx = %d W.\n", prx);  %-75.1945 dBm o -115.1945 dBW

%El campo recibido en espacio libre no es el E_et2, es un E_o, por lo que
%si que hay que tener en cuenta las perdidas
%Chequear e_o = 3.1623 uV/m viene de los 70dBu
%e_rx = e_0/sqrt(lad)