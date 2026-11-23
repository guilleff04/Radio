% Datos del problema (Atenuador variable como mecanismo de protección)
%No hay pérdidas ni por reflexión ni difracción
clear; clc;

f       = 18e9;          % Frecuencia (Hz)
K       = 0.07708;       % Parámetro k (UIT-R P.838)
alpha   = 1.0025;        % Parámetro alpha (UIT-R P.838)
d_vanos = [25e3, 19e3];  % Distancia de cada vano (m)
d       = sum(d_vanos);  % Distancia total (m)
N_eq    = [2, 2];        % Nº de equipos en cada vano

Gant    = 34.6;          % Ganancia de antena (dB)
Lt      = 1;             % Pérdidas en terminales (dB)
lt      = 10^(Lt/10);    % Pérdidas en terminales (lineal)
TH      = -98;           % Umbral de recepción (dBm)

lat     = 41.41316;      % Latitud (º)
lon     = 141.03075;     % Longitud (º)

MTTR    = 4;             % Horas
MTBF    = 589900;        % Horas
Utotal  = 0.01;          % Indisponibilidad total objetivo (%)

% Parámetros de transmisión (para apartados posteriores)
Rb_info = 155e6;
M       = 64;
Rb      = Rb_info * 7 / 5;
Bn      = Rb / log2(M);

% a) Reparto de indisponibilidad por lluvia y tasa de lluvia R0.01
Ueq    = sum(N_eq) * (100 * MTTR) / (MTBF + MTTR); % Indisponibilidad por equipos (%)
qtotal = Utotal - Ueq;                             % Indisponibilidad disponible para lluvia (%)
q      = d_vanos * (qtotal / d);                   % Reparto proporcional por vano (%)

[Rp, ~, ~, ~, ~] = itur_p0837_7_annex1(0.01, lat, lon, 0);

% Vano 1 (25 km, directo)
[Lbf1, Latm1] = Calcular_Lb_std(d_vanos(1), f);
Lb1  = Lbf1 + Latm1;
Fq1  = desv_lluvia_terrenal(f, d_vanos(1), Rp, K, alpha, q(1));
Ptx1 = TH + Fq1 + Lb1 - 2 * Gant + 2 * Lt; % dBm

% Vano 2 (19 km, con repetidor pasivo reflector)
d_BC = 7e3;  % Subtramo B-C (m)
d_CD = 12e3; % Subtramo C-D (m)

[Lbf_BC, Latm_BC] = Calcular_Lb_std(d_BC, f);
[Lbf_CD, Latm_CD] = Calcular_Lb_std(d_CD, f);

% Parámetros del repetidor pasivo (reflector)
angulo_deg  = 43;   % Ángulo de reflexión (º)
S_geom      = 1.5;  % Superficie geométrica (m^2)
rendimiento = 0.92; % Rendimiento del reflector

lambda = 3e8 / f;
S_ef   = S_geom * cosd(angulo_deg / 2);
G_rp   = 10 * log10((4 * pi / lambda^2) * S_ef);
Lt_rp  = 10 * log10(1 / rendimiento);
L_rp   = -2 * G_rp + Lt_rp;

% Atenuación básica total del Vano 2 (sin lluvia) y desvanecimiento
Lb2  = Lbf_BC + Latm_BC + L_rp + Lbf_CD + Latm_CD;
Fq2  = desv_lluvia_terrenal(f, d_vanos(2), Rp, K, alpha, q(2));
Ptx2 = TH + Fq2 + Lb2 - 2 * Gant + 2 * Lt; % dBm

% Resumen de resultados
fprintf('--- REPETIDOR PASIVO (VANO 2) ---\n');
fprintf('Ganancia del reflector (G_rp)     : %.2f dB\n', G_rp);
fprintf('Pérdida equivalente (L_rp)        : %.2f dB\n\n', L_rp);

Vano    = (1:length(d_vanos))';
Resumen = table(Vano, d_vanos'/1e3, q', [Lb1; Lb2], [Fq1; Fq2], [Ptx1; Ptx2], ...
    'VariableNames', {'Vano', 'd_km', 'q_lluvia_pct', 'Lb_dB', 'Fq_dB', 'Ptx_dBm'});

disp(Resumen);