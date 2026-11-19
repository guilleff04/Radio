%Despolarizacion con lluvia terrenal
clear all;clc;
%Datos: No hay perdidas ni por difraccion ni por reflexion

% --- Variables del entorno y sistema ---
f_Hz = 28.5e9;        % Frecuencia (Hz)
d_m = 21e3;           % Distancia (m)

% --- Variables de transmisión y antenas ---
Ptx_max = 31.2;       % Potencia máxima del ATPC en tempestad (dBm)
G1 = 42.8;            % Ganancia antena 1 nominal (dBi)
atenuacion_4deg = 22; % Atenuación de la antena 2 (desviada 4º)
G2 = G1 - atenuacion_4deg; 
Lt = 1;               % Pérdidas en terminales (dB)


% --- Variables de los componentes del receptor ---
G_LNA = 15;           % Ganancia LNA (dB)[cite: 98]
F_LNA = 5;            % Figura de ruido LNA (dB)[cite: 98]
L_mezclador = 8;      % Pérdidas del mezclador (= Figura de ruido) (dB)[cite: 98]

% --- Variables de la señal ---
Rb = 40e6;            % Régimen binario (bps)[cite: 98]
M = 16;               % 16QAM (4 bits/símbolo)
roll_off = 0.4;       
CNR_ideal = 11;       % CNR ideal (dB)[cite: 98]
degradacion = 1.5;    % Degradación del filtro (dB)[cite: 98]

%% 1) Figura de ruido máxima del amplificador
% Llamada a tu función para Lbf (ignoramos Latm según enunciado)
[Lbf, Latm] = Calcular_Lb_std(d_m, f_Hz);
Lb=Lbf+Latm;
% Balance de enlace para obtener la potencia recibida en el peor caso
MD=Ptx_max-3.5;
PrxCN = Ptx_max - Lt + G1 - Lb - MD + G2 - Lt; 

% Ancho de banda y ruido térmico
B = (Rb / log2(M)) ;%* (1 + roll_off)
Nth = -174 + 10*log10(B);
CNR_req = CNR_ideal + degradacion;

% Umbral de sensibilidad 
TH = PrxCN;

% Figura de Ruido Equivalente total (Feq) en dB
Feq_dB = TH - Nth - CNR_req;

% Conversión a veces para la fórmula de Friis
f_eq = 10^(Feq_dB / 10);
f_LNA = 10^(F_LNA / 10);
g_LNA = 10^(G_LNA / 10);
f_mezclador = 10^(L_mezclador / 10); 
g_mezclador = 10^(-L_mezclador / 10); 

% Friis: Despeje de la figura de ruido del amplificador (tercer elemento)
f_amp = (f_eq - f_LNA - (f_mezclador - 1)/g_LNA) * (g_LNA * g_mezclador) + 1;
F_amp_dB = 10*log10(f_amp);

disp('--- RESULTADOS EJERCICIO 1 ---');
fprintf('Potencia Recibida (Prx)     : %.2f dBm\n', PrxCN);
fprintf('Figura de ruido global (Feq): %.2f dB\n', Feq_dB);
fprintf('Figura de ruido Amplif. (F) : %.2f dB\n', F_amp_dB);

%% 2) MTTR máximo
MTBF = 880000; % (horas)
U_total_eq = 0.07; % Indisponibilidad total deseada 

% Enlace con 2 terminales (se divide el objetivo a la mitad por equipo)
U_eq_individual = U_total_eq / 2; 

% Despeje de la fórmula de disponibilidad individual
MTTR_max = (U_eq_individual * MTBF) / (100 - U_eq_individual);
fprintf('MTTR máximo de los equipos  : %.2f horas\n\n', MTTR_max);