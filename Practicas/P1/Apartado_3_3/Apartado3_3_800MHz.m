clear
clc

f = 800e6; %Hz
c = 3e8; %m/s
lambda = c/f; %m
K = 4/3; 
Rt = 6371e3; %m
 

h_et1=15; %m
h_et2=23; %m
ee_et1=7.835e2; %m
ee_et2=7.826e2; %m
d=1.559e+04; %m
do1=[4.09e3; 8.799e3;  9.85e3;  10.909e3]; %m
eeo=[780.083; 778.4;  799.299;  781.179]; %m con felcha
Obst=1; %con obstáculo
%Valores sin importancia
sigma_ee=0; %m
epsilon_r=0;
sigma=0; %S/m
horizontal=0; %polarización vertical
Uni=0;

Ptet1=33;%dBm
Ptet2=33;%dBm
Th=-67;%dBm
Get1=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet1=1; %dB
Get2=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet2=1; %dB



[Lad, Lad_dif, Lad_ref, Lad_atm, Lbf] = Calcular_Lad(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, sigma_ee, epsilon_r, sigma, horizontal, Obst, Uni);



TablaResultados = table(Lad, Lad_dif, Lad_ref, Lad_atm, Lbf, 'VariableNames', {'Lad(dB)', 'Lad_dif(dB)', 'Lad_ref(dB)', 'Lad_atm(dB)', 'Lbf(dB)'});

disp(TablaResultados);