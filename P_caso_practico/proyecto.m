clear; clc; close all;
% --- Parámetros del enlace y equipos ---
% Equipo: Alcatel-Lucent 9500 MXC (256 QAM, 28 MHz, 23 GHz, Pol. Horizontal)
% Antena: SHP3-23/B (Mid Band) | Mecanismo: Atenuador variable
f        = 23e9;        % Frecuencia (Hz)
G_ant    = 43.6;        % Ganancia Mid Band SHP3-23/B (dBi)
Lt       = 1.5;         % Pérdidas en terminales (dB)

% Valores garantizados (-2 dB en Ptx, +2 dB en TH)
Ptx_nom  = 13.5;        % dBm (256 QAM a 23 GHz)
TH_nom   = -64.5;       % dBm (256 QAM a 23 GHz, BER 10^-6)
Ptx      = Ptx_nom - 2; % 11.5 dBm
TH       = TH_nom + 2;  % -62.5 dBm

% Fiabilidad de equipos
MTTR     = 24;               % horas (Alcatel-Lucent 9500)
MTBF     = 20 * 365.25 * 24; % 20 años en horas (175320 h)
U_obj    = 0.5;              % Objetivo de indisponibilidad total (%)

% --- Parámetros de lluvia (UIT-R P.837 y P.838 a 23 GHz, Pol. Horizontal) ---
k_H     = 0.1286; 
alpha_H = 1.0214;

 % --- Latitud y Longitud media entre las estaciones terminales trazando una línea recta
lat_mid = 38.494097;
lon_mid = -0.752061;
d_total  = 36.61e3;     % Distancia en línea recta Alicante - Villena (m)

% --- Constantes físicas ---
c      = 3e8;               % Velocidad de la luz (m/s)
lambda = c / f;             % Longitud de onda (m) usando f = 23 GHz de Tarea 1
R      = earthRadius('m');  % Radio de la Tierra (m)
K      = 4/3;               % Factor k en condiciones normales

% --- Datos de simulación de lluvia (WNetLab) ---
horas_lluvia_mes_vano1 = [0.4126, 0.3741, 0.4150, 0.3861, 0.4095, 0.3964, 0.4131, 0.4118, 0.3876, 0.4257, 0.3934, 0.4093];
horas_lluvia_mes_vano2 = [0.6860, 0.6327, 0.6900, 0.6822, 0.7072, 0.6668, 0.6944, 0.6924, 0.6829, 0.7031, 0.6886, 0.6758];
horas_lluvia_mes_vano3 = [0.2799, 0.2543, 0.2781, 0.2722, 0.2855, 0.2729, 0.2827, 0.2841, 0.2709, 0.2882, 0.2806, 0.2760];
horas_lluvia = [horas_lluvia_mes_vano1; horas_lluvia_mes_vano2;horas_lluvia_mes_vano3];
% --- Llamada a TAREA 1 ---
[N_diseno, N_min, Resumen_T1, Rp_T1] = calcular_vanos(f, d_total, G_ant, Lt, Ptx, TH, MTTR, MTBF, U_obj, lat_mid, lon_mid, k_H, alpha_H);

%--- Llamada a TAREA 2 ---
h_antenas = [10, 10, 10, 10]; %Modificar aqui la altura de las antenas
[d_vanos, lat_mid_vanos, lon_mid_vanos, ee_estaciones, ~] = representacion(f, G_ant, Lt, Ptx, TH, lambda, R, K, h_antenas);

% --- Llamada a TAREA 3 ---
[Prx_CN, MD, q_teorica, q_sim, U_teorica, U_sim] = calcular_indisponibilidad( f, Ptx, Lt, G_ant, TH, d_vanos, lat_mid_vanos, lon_mid_vanos, horas_lluvia);