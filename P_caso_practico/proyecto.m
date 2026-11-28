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
horas_lluvia_mes_vano1 = [0.4021, 0.3764, 0.4124, 0.3889, 0.4138, 0.4012, 0.4125, 0.4085, 0.3924, 0.4077, 0.4082, 0.4215];
horas_lluvia_mes_vano2 = [0.7106, 0.06395, 0.6934, 0.6793, 0.686, 0.6766, 0.6929, 0.6918, 0.6731, 0.6848, 0.6856, 0.7011];
horas_lluvia_mes_vano3 = [0.2916, 0.02623, 0.2779, 0.2787, 0.2892, 0.2669, 0.284, 0.2832, 0.2699, 0.2856, 0.2899, 0.2778];
horas_lluvia = [horas_lluvia_mes_vano1; horas_lluvia_mes_vano2;horas_lluvia_mes_vano3];
% --- Llamada a TAREA 1 ---
[N_diseno, N_min, Resumen_T1, Rp_T1] = calcular_vanos(f, d_total, G_ant, Lt, Ptx, TH, MTTR, MTBF, U_obj, lat_mid, lon_mid, k_H, alpha_H);

%--- Llamada a TAREA 2 ---
h_antenas = [10, 10, 10, 10]; %Modificar aqui la altura de las antenas
[d_vanos, lat_mid_vanos, lon_mid_vanos, ee_estaciones, ~] = representacion(f, G_ant, Lt, Ptx, TH, lambda, R, K, h_antenas);

% --- Llamada a TAREA 3 ---
[Prx_CN, MD, q_teorica, q_sim, U_teorica, U_sim] = calcular_indisponibilidad( f, Ptx, Lt, G_ant, TH, d_vanos, lat_mid_vanos, lon_mid_vanos, horas_lluvia);