%Determinar indisponibilidad a partir de Eb/En0
clear all; clc;

% --- Variables del entorno y sistema ---
f_Hz = 23e9;         % Frecuencia (Hz)
d_m = 30e3;          % Distancia (m)
Lat = 13.041643;     % Latitud
Lon = 77.039904;     % Longitud

% --- Ganancias y equipos ---
Gant = 46.3;         % dBi
Lt = 1;              % dB
G_LNA = 20;          % dB
F_LNA = 4;           % dB
G_mezclador = 10;    % dB
F_mezclador = 10;    % dB
L_CAG = 25;          % Atenuador máximo (Margen de Desvanecimiento) 
PIRE = 66;           % dBm
MTTR = 84;           % h
MTBF = 255e3;        % h

% --- Modulación ---
Rb = 271.25e6;       % bps
M = 128;             % 128QAM
roll_off = 0.2;      

%% 1) Degradación debida al filtro
% Llamada a tu función para pérdidas espaciales
[Lbf, ~] = Calcular_Lb_std(d_m, f_Hz);

% Balance de potencia y umbral
Prx_CN = PIRE - Lbf + Gant - Lt;
TH = Prx_CN - L_CAG;

% Figura de Ruido Equivalente (Friis)
f_LNA = 10^(F_LNA/10); 
g_LNA = 10^(G_LNA/10);
f_mezclador = 10^(F_mezclador/10);
f_eq = f_LNA + (f_mezclador - 1)/g_LNA;
Feq_dB = 10*log10(f_eq);

% Ancho de banda y ruido térmico
Rb_tx = Rb * (7/4);  % Aplicación del código FEC
B = (Rb_tx / log2(M)) ;%* (1 + roll_off)
Nth = -174 + 10*log10(B);

% Eb/N0 real
CNR_real = TH - Nth - Feq_dB;
EbN0_real = CNR_real - 10*log10(Rb_tx / B);

% Lectura ideal en gráfica
EbN0_ideal = 17.5;   % Aproximado para BER 10^-3
degradacion = EbN0_real - EbN0_ideal;

disp('--- RESULTADOS EJERCICIO 2 ---');
fprintf('Figura de ruido Eq. (Feq)   : %.2f dB\n', Feq_dB);
fprintf('Eb/N0 real disponible       : %.2f dB\n', EbN0_real);
fprintf('Degradación del filtro      : %.2f dB\n', degradacion);

%% 2) Indisponibilidad del radioenlace
% a) Obtener intensidad de lluvia al 0.01% usando tu función ITU
disp('Extrayendo R0.01 de mapas ITU...');
[Rp, ~, ~, ~, ~] = itur_p0837_7_annex1(0.01, Lat, Lon, 0);
R001 = Rp; 
disp(['R0.01 obtenida = ', num2str(R001), ' mm/h']);

% Parámetros k y alpha (Polarización Horizontal a 23 GHz)
k_H = 0.1286; 
alpha_H = 1.0214;

% c) Obtener la indisponibilidad por lluvia (q) usando la función analítica
% Se pasa el L_CAG (25 dB) como el desvanecimiento límite (Fq)
q_lluvia = q_terrenal(f_Hz, d_m, R001, k_H, alpha_H, L_CAG);

% d) Calcular la indisponibilidad total sumando equipos y lluvia
% Se pasan arrays con 2 elementos porque hay 2 equipos en serie (Tx y Rx)
[U_total, U_equipos] = calidad_disponibilidad([MTTR, MTTR], [MTBF, MTBF], q_lluvia);
