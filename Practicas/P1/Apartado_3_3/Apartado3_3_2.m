clear
clc

f = [1800e6, 2800e6, 3800e6, 4800e6, 7500e6, 12600e6, 17800e6, 23000e6]; %Hz
c = 3e8; %m/s
lambda = c./f; %m
K = 4/3; 
Rt = 6371e3; %m
 

h_et1=15; %m
h_et2=23; %m
ee_et1=7.835e2; %m
ee_et2=7.826e2; %m
d=1.559e+04; %m
do1=[8.9e3 9e3 9.119e3 9.209e3 9.369e3 9.439e3 9.479e3 9.499e3;  9.86e3 9.86e3 9.86e3 9.86e3 9.86e3 9.86e3 9.86e3 9.86e3;  10.64e3 10.469e3 10.419e3 10.359e3 10.259e3 10.169e3 10.109e3 10.089e3]; %m
eeo=[785.177 787.899 789.649 790.753 792.578 794.259 795.166 795.619;  809.376 809.376 809.376 809.376 809.376 809.376 809.376 809.376;  787.175 790.151 790.983 791.958 793.462 794.184 795.722 796.028]; %m con felcha
Obst=1; %con obstáculo
%Valores sin importancia
sigma_ee=0; %m
epsilon_r=0;
sigma=0; %S/m
horizontal=0; %polarización vertical

Ptet1=33; %dBm
Ptet2=33; %dBm
Th=-67; %dBm
Get1=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet1=1; %dB
Get2=14; %un unico valor es gmax o una matriz con dos filas (fila 1 valores de ganancia en dB y fila 2 valores de angulo)
Ltet2=1; %dB


n = length(f);
Lad = zeros(n ,1);
Lad_dif = zeros(n ,1);
Lad_ref = zeros(n ,1);
Lad_atm = zeros(n ,1);
Lbf = zeros(n ,1);


for i = 1 : length(f)
    if ((do1(end,i)-do1(1,i)) < (0.05*d))   %Si la distancia entre obst. es menor al 5% de la distancia, es obstaculo único, sino redondeado
        Uni=1;
        fprintf("Obstaculo unico \n");
    else
        Uni=0;
        fprintf("Obstaculo redondeado \n");
    end

    [Lad(i), Lad_dif(i), Lad_ref(i), Lad_atm(i), Lbf(i)] = Calcular_Lad(lambda(i), Rt, d, f(i), K, h_et1, ee_et1, h_et2, ee_et2, do1(:,i), eeo(:,i), sigma_ee, epsilon_r, sigma, horizontal, Obst, Uni);
end


TablaResultados = table(Lad, Lad_dif, Lad_ref, Lad_atm, Lbf, 'VariableNames', {'Lad(dB)', 'Lad_dif(dB)', 'Lad_ref(dB)', 'Lad_atm(dB)', 'Lbf(dB)'});

disp(TablaResultados);