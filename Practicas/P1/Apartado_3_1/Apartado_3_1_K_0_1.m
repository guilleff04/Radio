clear
clc

f = 1.8e9; %Hz
c = 3e8; %m/s
lambda = c/f; %m
K = 0.1; 
Rt = 6371e3; %m
 

h_et1=15; %m
h_et2=23; %m
ee_et1=7.835e2; %m
ee_et2=7.826e2; %m
d=1.559e+04; %m
do1=[ 2.8298e3 4.41969e3 6.11957e3 7.34949e3 8.17943e3 9.86931e3 11.8792e3]; %m
eeo=[768.687 779.798 742.531 744.205 740.695 799.376 778.893]; %m con felcha
Uni=0;

Ptet1=33;%dBm
Ptet2=33;%dBm
Th=-67;%dBm
Get1=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet1=1; %dB
Get2=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet2=1; %dB

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
[Lad_dif] = Calcular_Lad_dif(lambda, Rt, d, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, Uni);

TablaResultados = table(Lad_dif, Latm, Lbf, 'VariableNames', {'Lad_dif(dB)', 'Lad_atm(dB)', 'Lbf(dB)'});
disp(TablaResultados);