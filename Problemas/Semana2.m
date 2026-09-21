%----------Semana2----------%

clear;
clc;

f = 15*10^9;
c0 = 3*10^8;
lambda = c0/f;
Ptx = 32;
G = 20;
Lt = 0.9;
T = 15;
D_v = 7.5;
P = 101300;

K = 4/3;
Rt = earthRadius('m');

d = 34*10^3;

het1 = 35;
eeet1 = 287;

het2 = 30;
eeet2 = 294;

do1 = [5.2*10^3; 15*10^3; 21*10^3];
eeo = [308; 295; 311];

n = length(do1);
v_b = zeros(n ,1);
v_met1et2 = zeros(n ,1);
v_y = zeros(n ,1);
v_c = zeros(n ,1);
v_R1 = zeros(n ,1);
v_v = zeros(n ,1);
v_est = strings(n, 1);

si_difractan = 0;
no_difractan = 0;
Lad_dif = 0;
Lad_atm = 0;
Lad = 0;
Lb = 0;
PIRE = 0;
Prx = 0;

for i = 1 : length(do1)
    
    d2 = d-do1(i);
    v_b(i) = (do1(i)*d2)/(2*K*Rt);
    v_met1et2(i) = (het2+eeet2-het1-eeet1)/d;
    v_y(i) = v_met1et2(i)*do1(i)+het1+eeet1;
    v_c(i) = v_b(i)+eeo(i)-v_y(i);
    v_R1(i) = sqrt(lambda*((do1(i)*d2)/(do1(i)+d2)));
    v_v(i) = sqrt(2)*(v_c(i)/v_R1(i));

    if (v_v(i)>-0.78)
        v_est(i) = "Si Difracta";
        si_difractan = si_difractan + 1;
        
    else
        v_est(i) = "No Difracta";
        no_difractan = no_difractan + 1;
    end

end

TablaResultados = table(do1, eeo, v_b, v_met1et2, v_c, v_R1, v_v, v_est, 'VariableNames', {'do1(m)', 'eeo(m)', 'b', 'met1et2', 'c', 'R1', 'v', 'Estado'});

disp(TablaResultados);

fprintf("Si difractan %d obstáculos.\n", si_difractan);
fprintf("No difractan %d obstáculos.\n", no_difractan);

for i = 1 : length(do1)

    if(si_difractan == 1)
        if(v_est(i) == "Si Difracta")
            Lad_dif = 6.9+20*log10(sqrt((v_v(i)-0.1)^2+1)+v_v(i)-0.1);
        end
    end
end

fprintf("Lad_dif = %d.\n", Lad_dif);

Lad_atm = gaspl(d, f, T, P, D_v);
fprintf("Lad_atm = %d.\n", Lad_atm);

Lad = Lad_atm+Lad_dif;
fprintf("Lad = %d.\n", Lad);

Lb = 20*log10((4*pi*d)/lambda)+Lad;
fprintf("Lb = %d.\n", Lb);

PIRE = Ptx+G-Lt;
fprintf("PIRE = %d.\n", PIRE);

Prx = PIRE-Lb+G-Lt;
fprintf("Prx = %d.\n", Prx);

