% Tema 6: Planificación de sistema FDMA de comunicaciones por satélite
clear; clc;

% Datos del problema: FDMA
c = 3e8;                  % Velocidad de la luz (m/s)
k_B = 1.38e-23;           % Constante de Boltzmann (J/K)
T0 = 290;                 % Temperatura de referencia (K)

% Banda de Frecuencias Ku
f_up = 14e9; f_down = 12e9;  % Hz
d = 39e6;                    % m, distancia satélite-estación terrena
Lad_up = 2;                  % dB (0.5 gases + 1.5 margen adicional)
Lad_down = 1.75;             % dB (0.5 gases + 1.25 margen adicional)

% Estaciones terrenas (velocidades y número de estaciones)
Rb = [3e6, 5e6, 10e6];       % bps (3 tipos de portadora)
N_est = [4, 3, 1];           % número de estaciones de cada tipo
Rb_total = sum(N_est .* Rb); % bps (37 Mbps en total)

% Datos estación terrena
G_ant = 40;               % dB
T = 22;                   % K (temperatura de ruido de antena)
Lt = 0.3;                 % dB (guía-onda de conexión)
lt = 10^(Lt/10);          % unidades lineales
G_LNA = 40;               % dB
g_LNA = 10^(G_LNA/10);    % unidades lineales
F_LNA = 0.5;              % dB
f_LNA = 10^(F_LNA/10);    % unidades lineales

% Datos del satélite
BW_trans = 36e6;          % Hz
BW_guarda = 1.5e6;        % Hz (a cada lado)
flujo_sat = -98;          % dBW/m^2
G_T = 10;                 % dB/K
PIRE_sat = 52;            % dBW

% Modulación QAM con factor rolloff=0.4, codificación FEC=5/6
rolloff = 0.4;
FEC = 5/6;
Eb_No_min = 11.5;         % dB

% 1. Calcula la PIRE en cielo claro para cada estación terrena (saturación)
PIRE_ET_sat_total = flujo_sat + 10*log10(4*pi*d^2) + Lad_up; % dBW

% Reparto proporcional al ancho de banda ocupado (misma modulación/FEC -> prop. a Rb)
PIRE_ET_sat = PIRE_ET_sat_total + 10*log10(Rb / Rb_total);   % dBW

fprintf('=== 1. PIRE EN CIELO CLARO (SATURACIÓN) ===\n');
fprintf('PIRE total en saturación: %.2f dBW\n', PIRE_ET_sat_total);
for i = 1:length(Rb)
    fprintf('  Portadora %2.0f Mbps (%d est.): %.2f dBW\n', Rb(i)/1e6, N_est(i), PIRE_ET_sat(i));
end
fprintf('\n');

% 2. Calcula la G/T de las estaciones terrenas
% Temperatura de ruido equivalente referida a la salida de la antena (punto A)
T_total_A = T + T0*(lt - 1) + T0*(f_LNA - 1)*lt; % K
G_T_ET = G_ant - 10*log10(T_total_A);            % dB/K

fprintf('=== 2. G/T DE LAS ESTACIONES TERRENAS ===\n');
fprintf('Temperatura equivalente total (T_total^A): %.2f K\n', T_total_A);
fprintf('G/T estación terrena: %.2f dB/K\n\n', G_T_ET);

% 3. Cálculo de C/N0 total del sistema para cada tipo de portadora
% Punto de trabajo óptimo: IBO = -4 dB, OBO = -1.3 dB, C/I0 = 83 dBHz
IBO = -4;       % dB
OBO = -1.3;     % dB
C_I0 = 83;      % dBHz

% Pérdidas básicas en espacio libre y totales (UL y DL)
Lbf_up = 20*log10(4*pi*d*f_up/c);
LB_up = Lbf_up + Lad_up;

Lbf_down = 20*log10(4*pi*d*f_down/c);
LB_down = Lbf_down + Lad_down;

% PIRE en el punto de trabajo
PIRE_ET_pt = PIRE_ET_sat + IBO;
PIRE_sat_i = PIRE_sat + 10*log10(Rb / Rb_total);
PIRE_sat_pt = PIRE_sat_i + OBO;

% Relaciones C/N0 ascendente y descendente (dBHz)
CN0_up = PIRE_ET_pt - LB_up + G_T - 10*log10(k_B);
CN0_down = PIRE_sat_pt - LB_down + G_T_ET - 10*log10(k_B);

% Combinación en unidades lineales con C/I0
cn0_up = 10.^(CN0_up / 10);
cn0_down = 10.^(CN0_down / 10);
ci0 = 10^(C_I0 / 10);

cn0_total = 1 ./ (1./cn0_up + 1./cn0_down + 1/ci0);
CN0_total = 10*log10(cn0_total); % dBHz

fprintf('=== 3. RELACIONES C/N0 DEL SISTEMA ===\n');
for i = 1:length(Rb)
    fprintf('  Portadora %2.0f Mbps -> UL: %.2f dBHz | DL: %.2f dBHz | Total: %.2f dBHz\n', ...
        Rb(i)/1e6, CN0_up(i), CN0_down(i), CN0_total(i));
end
fprintf('\n');

% 4. Comprobación de objetivo de calidad y ancho de banda del transpondedor
% Objetivo de calidad: Eb/N0 >= 11.5 dB
Eb_N0 = CN0_total - 10*log10(Rb); % dB

fprintf('=== 4. COMPROBACIÓN DE CALIDAD Y ANCHO DE BANDA ===\n');
for i = 1:length(Rb)
    if Eb_N0(i) >= Eb_No_min
        estado = 'CUMPLE';
    else
        estado = 'NO CUMPLE';
    end
    fprintf('  Portadora %2.0f Mbps -> Eb/N0 = %.2f dB (Margen: %+.2f dB) -> %s\n', ...
        Rb(i)/1e6, Eb_N0(i), Eb_N0(i) - Eb_No_min, estado);
end

% Ancho de banda del transpondedor
BW_util = BW_trans - 2*BW_guarda; % Hz (33 MHz)
Rb_cod_total = Rb_total / FEC;    % bps (tasa codificada total)

% Comprobación para 4-QAM (peor caso en ancho de banda) y 16-QAM
M_vals = [4, 16];
fprintf('\nAncho de banda útil disponible: %.2f MHz\n', BW_util/1e6);
for M = M_vals
    BW_req = (Rb_cod_total / log2(M)) * (1 + rolloff);
    if BW_req <= BW_util
        estado_bw = 'SUFICIENTE';
    else
        estado_bw = 'INSUFICIENTE';
    end
    fprintf('  %2d-QAM -> BW requerido: %.2f MHz -> %s\n', M, BW_req/1e6, estado_bw);
end
fprintf('\n');

% 5. Márgenes dinámicos frente a desvanecimientos por lluvia
% Todas las estaciones tienen latitud > 36°N => beta = 0 (UIT-R)
F001_up = 10;     % dB (atenuación por lluvia superada el 0.01% en UL)
q_up = 0.005;     % % de tiempo objetivo en UL

F001_down = 8;    % dB (atenuación por lluvia superada el 0.01% en DL)
q_down = 0.05;    % % de tiempo objetivo en DL

beta = 0;         % latitud > 36°N

% Fórmula UIT-R (log() en MATLAB es logaritmo neperiano ln)
exp_up = -(0.655 + 0.033*log(q_up) - 0.045*log(F001_up) - beta);
Fq_up = F001_up * (q_up / 0.01)^exp_up;

exp_down = -(0.655 + 0.033*log(q_down) - 0.045*log(F001_down) - beta);
Fq_down = F001_down * (q_down / 0.01)^exp_down;

fprintf('=== 5. MÁRGENES DINÁMICOS FRENTE A LLUVIA ===\n');
fprintf('  Enlace ascendente  (q = %.3f%%): %.2f dB\n', q_up, Fq_up);
fprintf('  Enlace descendente (q = %.3f%%): %.2f dB\n', q_down, Fq_down);