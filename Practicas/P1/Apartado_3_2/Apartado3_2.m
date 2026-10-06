clear
clc

f = 1.8e9; %Hz
c = 3e8; %m/s
lambda = c/f; %m
K = [2/3; 0.75; 1; 4/3]; 
Rt = 6371e3; %m
 

h_et1=15; %m
h_et2=23; %m
ee_et1=7.835e2; %m
ee_et2=7.826e2; %m
d=1.559e+04; %m
do1=[8.9093e3; 9.86931e3; 10.6493e3]; %m
eeo=[785.177; 799.376; 787.175]; %m con felcha
Uni=0;

Ptet1=33;%dBm
Ptet2=33;%dBm
Th=-67;%dBm
Get1=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet1=1; %dB
Get2=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet2=1; %dB

n = length(K);
Lad_dif = zeros(n ,1);
Latm = zeros(n ,1);
Lbf = zeros(n ,1);


for i = 1 : length(K)
    [Lbf(i), Latm(i)] = Calcular_Lb_std(lambda, d, f);
    [Lad_dif(i)] = Calcular_Lad_dif(lambda, Rt, d, K(i), h_et1, ee_et1, h_et2, ee_et2, do1, eeo, Uni);
end


TablaResultados = table(Lad_dif, Latm, Lbf, 'VariableNames', {'Lad_dif(dB)', 'Lad_atm(dB)', 'Lbf(dB)'});

disp(TablaResultados);