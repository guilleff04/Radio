%% Datos del problema (Vanos, polarización alterna y CAG)
clear; clc;

f         = 38e9;               % Frecuencia (Hz)
d_vanos_1 = [15e3, 13e3, 16e3]; % Enlace 1: ET1-EN-RA-ET2 (H-V-H) (m)
d_vanos_2 = [15e3, 24e3];       % Enlace 2: ET1-EN-ET3 (H-V) (m)

% Parámetros de lluvia 
K_1     = [0.4001, 0.3844 , 0.4001]; %H-V-H
alpha_1 = [0.8816, 0.8552 , 0.8816]; %H-V-H
lat     = 41.0504;              % Latitud (º)
lon     = -5.3843;              % Longitud (º)

% Modulación QPSK y receptor
Rb_info       = 155e6;          % Tasa de bit de información (bps)
factor_rolloff = 0.4;           % Factor de roll-off
degradacion   = 1.2;            % Degradación (dB)
Eb_No_min     = 15;             % Eb/No mínima (dB)

G_max      = 33.4;              % Ganancia máxima de antena (dB)
MD         = 48;                % Margen dinámico con CAG (dB)
Lt         = 1.8;               % Pérdidas en terminales (dB)
lt         = 10^(Lt/10);
F_receptor = 7;                 % Figura de ruido del receptor (dB)
f_receptor = 10^(F_receptor/10);

% Equipos
MTTR   = 6;                     % Horas
MTBF   = 42850;                 % Horas (corregido sin punto decimal)
N_eq_1 = [2, 1.5, 1.5];         % Nº equipos por vano (Enlace 1)
N_eq_2 = [2, 2];                % Nº equipos por vano (Enlace 2)

Ueq1 = N_eq_1 * (100 * MTTR) / (MTBF + MTTR); % (%)
Ueq2 = N_eq_2 * (100 * MTTR) / (MTBF + MTTR); % (%)

% Repetidor pasivo (RP)
angulo_deg  = 119;              % Ángulo en RP según figura (º)
S_geom      = 1;                % Superficie geométrica (m^2)
rendimiento = 0.90;             % Rendimiento del reflector

lambda = 3e8 / f;
Sef    = S_geom * cosd(angulo_deg / 2);
G_rp   = 10 * log10((4 * pi / lambda^2) * Sef);
Lt_rp  = 10 * log10(1 / rendimiento);
L_rp   = -2 * G_rp + Lt_rp;

% 1) Calidad de disponibilidad total para el radioenlace 1 (3 vanos)
[Rp, ~, ~, ~, ~] = itur_p0837_7_annex1(0.01, lat, lon, 0);

n_vanos_1 = length(d_vanos_1);
q1        = zeros(1, n_vanos_1);

for i = 1:n_vanos_1
    q1(i) = q_terrenal(f, d_vanos_1(i), Rp, K_1(i), alpha_1(i), MD);
end

U_lluvia_1     = sum(q1);
U_eq_1         = sum(Ueq1);
Utotal_enlace1 = U_lluvia_1 + U_eq_1;

% 2) PIRE generada por la ET3 (tramo ET3 -> RP -> EN del enlace 2)
% Cálculo del umbral de recepción (TH) en EN
To         = 290;               % K
K_ruido    = 1.38e-23;          % J/K
Eb_No_real = Eb_No_min + degradacion; % dB

T_t  = To * (lt - 1);
T_rx = To * (f_receptor - 1);
T_eq = (To / lt) + (T_t / lt) + T_rx; % K

No = 10 * log10(K_ruido * T_eq) + 30; % dBm/Hz
TH = Eb_No_real + 10 * log10(Rb_info) + No; % dBm

% Pérdidas del tramo ET3 -> RP -> EN , miramos elementos no vano
d_ET3_RP = 13.2e3; % m
d_RP_EN  = 14.5e3; % m

[Lbf_ET3_RP, Latm_ET3_RP] = Calcular_Lb_std(d_ET3_RP, f);
[Lbf_RP_EN,  Latm_RP_EN]  = Calcular_Lb_std(d_RP_EN, f);

Lb_tramo_ET3 = Lbf_ET3_RP + Latm_ET3_RP + L_rp + Lbf_RP_EN + Latm_RP_EN;

% Con CAG: Prx_CN = PIRE_ET3 - Lb_tramo_ET3 + G_max - Lt = TH
PIRE_ET3_dBm = TH + Lb_tramo_ET3 - G_max + Lt; % dBm
PIRE_ET3_dBW = PIRE_ET3_dBm - 30;              % dBW

% Resumen de resultados
Vano = (1:n_vanos_1)';
Resumen_E1 = table(Vano, d_vanos_1'/1e3, q1', Ueq1', ...
    'VariableNames', {'Vano', 'd_km', 'U_lluvia_pct', 'U_eq_pct'});

disp('--- ENLACE 1: DISPONIBILIDAD ---');
disp(Resumen_E1);
fprintf('Indisponibilidad total Enlace 1 : %.6f %%\n', Utotal_enlace1);
fprintf('Disponibilidad total Enlace 1   : %.6f %%\n\n', 100 - Utotal_enlace1);

fprintf('--- ENLACE 2: TRAMO ET3 -> RP -> EN ---\n');
fprintf('Umbral de recepción (TH)        : %.2f dBm\n', TH);
fprintf('Pérdida equivalente RP (L_rp)   : %.2f dB\n', L_rp);
fprintf('Atenuación básica tramo (Lb)    : %.2f dB\n', Lb_tramo_ET3);
fprintf('PIRE generada por ET3           : %.2f dBm (%.2f dBW)\n', PIRE_ET3_dBm, PIRE_ET3_dBW);