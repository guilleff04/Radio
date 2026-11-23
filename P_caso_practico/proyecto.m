%% TAREA 1 - Estudio de Viabilidad (Alicante - Villena)
% Equipo: Alcatel-Lucent 9500 MXC (256 QAM, 28 MHz, 23 GHz, Pol. Horizontal)
% Antena: SHP3-23/B (Mid Band) | Mecanismo: Atenuador variable
clear; clc;

% --- Parámetros del enlace y equipos ---
f        = 23e9;        % Frecuencia (Hz)
d_total  = 36.61e3;     % Distancia en línea recta Alicante - Villena (m)
G_ant    = 44.8;        % Ganancia Mid Band SHP3-23/B (dBi)
Lt       = 1.5;         % Pérdidas en terminales (dB)

% Valores garantizados (-2 dB en Ptx, +2 dB en TH)
Ptx_nom  = 13.5;        % dBm (256 QAM a 23 GHz)
TH_nom   = -64.5;       % dBm (256 QAM a 23 GHz, BER 10^-6)
Ptx      = Ptx_nom - 2; % 11.5 dBm
TH       = TH_nom + 2;  % -62.5 dBm

% Fiabilidad de equipos
MTTR     = 24;              % horas (Alcatel-Lucent 9500)
MTBF     = 20 * 365.25 * 24; % 20 años en horas (175320 h)
U_obj    = 0.5;             % Objetivo de indisponibilidad total (%)

% --- Parámetros de lluvia (UIT-R P.837 y P.838 a 23 GHz, Pol. Horizontal) ---
lat_mid = 38.494097;
lon_mid = -0.752061;
k_H      = 0.1286; 
alpha_H  = 1.0214; 

[Rp, ~, ~, ~, ~] = itur_p0837_7_annex1(0.01, lat_mid, lon_mid, 0);

% Análisis para 1, 2, 3 y 4 vanos equidistantes (sin Ldif ni Lreflex)
vanos_vec = 1:4;
n_casos   = length(vanos_vec);

d_vano_km  = zeros(1, n_casos);
Prx_CN_vec = zeros(1, n_casos);
MD_vec     = zeros(1, n_casos);
U_lluvia   = zeros(1, n_casos);
U_equipos  = zeros(1, n_casos);
U_total    = zeros(1, n_casos);
Cumple     = strings(1, n_casos);

for idx = 1:n_casos
    N = vanos_vec(idx);
    d_vano = d_total / N; % Longitud de cada vano equidistante (m)
    d_vano_km(idx) = d_vano / 1e3;
    
    % Pérdidas en condiciones normales (solo espacio libre + gases)
    [Lbf, Latm] = Calcular_Lb_std(d_vano, f);
    Lb = Lbf + Latm;
    
    % Potencia recibida en CN y margen dinámico (atenuador variable)
    Prx_CN = Ptx - Lt + G_ant - Lb + G_ant - Lt; % dBm
    MD     = Prx_CN - TH;                        % dB
    
    Prx_CN_vec(idx) = Prx_CN;
    MD_vec(idx)     = MD;
    
    % Indisponibilidad por lluvia de un vano y total (N vanos iguales)
    if MD > 0
        q_vano = q_terrenal(f, d_vano, Rp, k_H, alpha_H, MD);
        U_lluvia(idx) = N * q_vano;
    else
        U_lluvia(idx) = 100;
    end
    
    % Indisponibilidad por equipos (2 equipos por cada vano -> 2*N en total)
    U_equipos(idx) = (2 * N) * (MTTR * 100) / (MTBF + MTTR);
    
    % Indisponibilidad total del enlace
    U_total(idx) = U_lluvia(idx) + U_equipos(idx);
    
    if U_total(idx) <= U_obj
        Cumple(idx) = "OK";
    else
        Cumple(idx) = "NO";
    end
end

% Tabla resumen de resultados
Resumen = table(vanos_vec', d_vano_km', Prx_CN_vec', MD_vec', U_lluvia', U_equipos', U_total', Cumple', ...
    'VariableNames', {'N_Vanos', 'd_vano_km', 'Prx_CN_dBm', 'MD_dB', 'U_lluvia_pct', 'U_eq_pct', 'U_total_pct', 'Objetivo_0_5'});

disp(Resumen);

% Regla del enunciado: si cumple con N vanos, el diseño teórico usa N + 1 vanos
idx_ok = find(U_total <= U_obj, 1, 'first');
if ~isempty(idx_ok)
    N_min = vanos_vec(idx_ok);
    fprintf('Mínimo de vanos que cumple objetivo (<= %.2f%%): %d vano(s).\n', U_obj, N_min);
    fprintf('Número de vanos teórico a diseñar (N + 1): %d vanos.\n', N_min + 1);
else
    fprintf('Ninguna configuración de 1 a 4 vanos cumple el objetivo de %.2f%%.\n', U_obj);
end

%%  TAREA 2 - Planteamiento geográfico, perfiles del terreno y Fresnel
close all;clc;

% --- Constantes físicas ---
c      = 3e8;         % Velocidad de la luz (m/s)
lambda = c / f;       % Longitud de onda (m) usando f = 23 GHz de Tarea 1
Rt     = 6371e3;      % Radio real de la Tierra (m)
k_std  = 4/3;         % Factor k en condiciones normales

% --- Estaciones y coordenadas (º decimales) ---
nombres_T2 = {'Alicante', 'E1', 'E2', 'E3', 'E4', 'E5', 'Villena'};
lat_T2     = [38.349067, 38.365194, 38.383011, 38.423031, 38.587194, 38.630708, 38.639131];
lon_T2     = [-0.652186, -0.677897, -0.744053, -0.797100, -0.822486, -0.871489, -0.851939];

% --- ALTURAS DE ANTENAS (m) ---
% <-- SUSTITUIR por las alturas definitivas obtenidas en WNetLab (10 a 60 m)
% Actualmente tiene las alturas provisionales de tu documento:
h_antenas = [15, 23, 15, 23, 15, 23, 15];

n_vanos_T2 = length(nombres_T2) - 1;

% Bucle de cálculo y representación gráfica por vano (Tarea 2)
for i = 1:n_vanos_T2
    est1 = nombres_T2{i};
    est2 = nombres_T2{i+1};
    h1   = h_antenas(i);
    h2   = h_antenas(i+1);

    % <--- RELLENAR / CARGAR PERFIL DEL TERRENO DEL VANO i --->
    % Debes obtener dos vectores del mismo tamaño:
    %   d_km      : vector de distancias desde est1 hasta est2 (en km)
    %   z_terreno : vector de elevaciones sobre el nivel del mar (en m)
    %
    % Ejemplo:
    %   [d_km, z_terreno] = tu_funcion_terreno(lat_T2(i), lon_T2(i), lat_T2(i+1), lon_T2(i+1));
    % =====================================================================
    
    if ~exist('d_km', 'var') || ~exist('z_terreno', 'var')
        warning('Falta cargar d_km y z_terreno para el vano %s - %s.', est1, est2);
        continue;
    end
    
    % Distancias en metros
    d_m      = d_km * 1e3;
    d_tot    = d_m(end);     % Longitud total del vano (m)
    d_tot_km = d_km(end);    % Longitud total del vano (km)
    d1       = d_m;          % Distancia desde estación 1 (m)
    d2       = d_tot - d_m;  % Distancia hasta estación 2 (m)
    
    % --- Paso 2 (UIT-R P.530): Cálculo de k_99.9 ---
    k_999 = 157 / (144 + (2670 / d_tot_km));
    
    % --- Flecha terrestre (curvatura) para k = 4/3 y k_99.9 ---
    flecha_43  = (d1 .* d2) / (2 * k_std * Rt);
    flecha_999 = (d1 .* d2) / (2 * k_999 * Rt);
    
    % Perfiles de terreno equivalentes
    terreno_43  = z_terreno + flecha_43;
    terreno_999 = z_terreno + flecha_999;
    
    % --- Rayo directo (Línea de vista) ---
    y_ini  = z_terreno(1) + h1;
    y_fin  = z_terreno(end) + h2;
    y_rayo = y_ini + (y_fin - y_ini) * (d1 / d_tot);
    
    % --- Primera Zona de Fresnel (R1) y 0.6*R1 ---
    R1          = sqrt((lambda * d1 .* d2) / d_tot);
    fresnel_sup = y_rayo + R1;
    fresnel_inf = y_rayo - R1;
    fresnel_06  = y_rayo - 0.6 * R1;
    
    % --- Comprobación de despejamientos (Pasos 1 y 3) ---
    margen_paso1 = min(fresnel_inf - terreno_43); % Debe ser >= 0 (k = 4/3, 1ª Fresnel)
    margen_paso3 = min(y_rayo - terreno_999);     % Debe ser >= 0 (k_99.9, despej. 0)
    
    % --- Cálculo de Prx_CN del vano (para validar en WNetLab sin difracción) ---
    [Lbf_v, Latm_v] = Calcular_Lb_std(d_tot, f);
    Prx_CN_v        = Ptx - Lt + G_ant - (Lbf_v + Latm_v) + G_ant - Lt;
    
    fprintf('Vano %d (%s - %s | %.2f km | k_99.9 = %.3f):\n', i, est1, est2, d_tot_km, k_999);
    fprintf('  - Margen Paso 1 (k=4/3, 1ª Fresnel) : %+.2f m\n', margen_paso1);
    fprintf('  - Margen Paso 3 (k_99.9, despej. 0) : %+.2f m\n', margen_paso3);
    fprintf('  - Prx_CN (sin difracción)           : %.2f dBm\n\n', Prx_CN_v);
    
    % --- Gráfica (mismo estilo de colores que tu documento) ---
    figure('Name', sprintf('Vano %d: %s - %s', i, est1, est2), 'Color', 'w');
    hold on; grid on;
    
    plot(d_km, terreno_43,  'k-', 'LineWidth', 1.0, 'DisplayName', 'Terreno (k = 4/3)');
    plot(d_km, terreno_999, 'g-', 'LineWidth', 2.0, 'DisplayName', sprintf('Terreno (k_{99.9} = %.2f)', k_999));
    plot(d_km, y_rayo,      'b-', 'LineWidth', 1.5, 'DisplayName', 'Rayo directo (LoS)');
    plot(d_km, fresnel_sup, 'r-', 'LineWidth', 1.2, 'DisplayName', '1ª Zona de Fresnel (R_1)');
    plot(d_km, fresnel_inf, 'r-', 'LineWidth', 1.2, 'HandleVisibility', 'off');
    plot(d_km, fresnel_06,  'm-', 'LineWidth', 1.0, 'DisplayName', '0.6 \cdot R_1');
    
    xlabel('Distancia (km)');
    ylabel('Elevación (m)');
    title(sprintf('Vano %d: %s (h=%dm) - %s (h=%dm)', i, est1, h1, est2, h2));
    legend('Location', 'best');
    xlim([0, d_tot_km]);
    hold off;
    
    clear d_km z_terreno;
end

%% TASK 3 - Planificación final y comprobación de calidad
% (Continuación directa de Tarea 1 y Tarea 2)

% --- Distancias de los vanos definitivos (m) ---
% Se calculan automáticamente a partir de lat_T2 y lon_T2 
% Si prefieres usar las distancias exactas que te da WNetLab, sustituye este bucle
% por tu vector manual: d_vanos_T3 = [d1, d2, ...] * 1e3;
d_vanos_T3 = zeros(1, n_vanos_T2);
for i = 1:n_vanos_T2
    dlat = deg2rad(lat_T2(i+1) - lat_T2(i));
    dlon = deg2rad(lon_T2(i+1) - lon_T2(i));
    a_hav = sin(dlat/2)^2 + cosd(lat_T2(i)) * cosd(lat_T2(i+1)) * sin(dlon/2)^2;
    d_vanos_T3(i) = 2 * Rt * atan2(sqrt(a_hav), sqrt(1 - a_hav));
end

% --- Prealocación de vectores para los resultados finales ---
Tramo_T3    = strings(n_vanos_T2, 1);
Rp_T3       = zeros(n_vanos_T2, 1);
F001_T3     = zeros(n_vanos_T2, 1);
Prx_CN_T3   = zeros(n_vanos_T2, 1);
MD_T3       = zeros(n_vanos_T2, 1);
U_lluvia_T3 = zeros(n_vanos_T2, 1);
U_eq_T3     = zeros(n_vanos_T2, 1);
U_tot_T3    = zeros(n_vanos_T2, 1);

% Indisponibilidad por equipos de un vano (2 equipos por vano)
U_eq_vano = 2 * (MTTR * 100) / (MTBF + MTTR);

for i = 1:n_vanos_T2
    Tramo_T3(i) = sprintf('%s - %s', nombres_T2{i}, nombres_T2{i+1});
    d_v = d_vanos_T3(i);
    
    % 1. Punto medio del vano e intensidad de lluvia R0.01 (UIT-R P.837)
    lat_m = (lat_T2(i) + lat_T2(i+1)) / 2;
    lon_m = (lon_T2(i) + lon_T2(i+1)) / 2;
    [Rp_T3(i), ~, ~, ~, ~] = itur_p0837_7_annex1(0.01, lat_m, lon_m, 0);
    
    % 2. Desvanecimiento F0.01 (útil para la simulación anual en WNetLab)
    F001_T3(i) = desv_lluvia_terrenal(f, d_v, Rp_T3(i), k_H, alpha_H, 0.01);
    
    % 3. Balance en condiciones normales (sin difracción gracias a las alturas de Tarea 2)
    [Lbf_v, Latm_v] = Calcular_Lb_std(d_v, f);
    Prx_CN_T3(i)    = Ptx - Lt + G_ant - (Lbf_v + Latm_v) + G_ant - Lt;
    MD_T3(i)        = Prx_CN_T3(i) - TH; % Fq = MD
    
    % 4. Indisponibilidades del vano (lluvia, equipos y total)
    if MD_T3(i) > 0
        U_lluvia_T3(i) = q_terrenal(f, d_v, Rp_T3(i), k_H, alpha_H, MD_T3(i));
    else
        U_lluvia_T3(i) = 100;
        warning('El vano %s no tiene margen positivo (MD <= 0).', Tramo_T3(i));
    end
    
    U_eq_T3(i)  = U_eq_vano;
    U_tot_T3(i) = U_lluvia_T3(i) + U_eq_T3(i);
end

% --- Totales del radioenlace completo ---
U_lluvia_final = sum(U_lluvia_T3);
U_eq_final     = sum(U_eq_T3);
U_total_final  = sum(U_tot_T3);

% Resumen final por vanos (para validar en la pantalla Calidad de WNetLab)
Resumen_T3 = table(Tramo_T3, (d_vanos_T3'/1e3), Rp_T3, F001_T3, Prx_CN_T3, MD_T3, U_lluvia_T3, U_eq_T3, U_tot_T3, ...
    'VariableNames', {'Tramo', 'd_km', 'R001_mmh', 'F001_dB', 'Prx_CN_dBm', 'MD_dB', 'U_lluvia_pct', 'U_eq_pct', 'U_tot_pct'});

disp('--- TAREA 3: PLANIFICACIÓN FINAL POR VANOS ---');
disp(Resumen_T3);

fprintf('Indisponibilidad total por lluvia  : %.6f %%\n', U_lluvia_final);
fprintf('Indisponibilidad total por equipos : %.6f %%\n', U_eq_final);
fprintf('INDISPONIBILIDAD TOTAL DEL ENLACE  : %.6f %%\n', U_total_final);

if U_total_final <= U_obj
    fprintf('RESULTADO: CUMPLE el objetivo de indisponibilidad (<= %.2f %%).\n\n', U_obj);
else
    fprintf('RESULTADO: NO CUMPLE el objetivo de indisponibilidad (<= %.2f %%).\n\n', U_obj);
end

% Comprobación de la simulación anual de lluvia en WNetLab (1 vano elegido)
% Elige el índice del vano que vas a simular en WNetLab (ej. el más largo o el 1)
vano_sim = 4; % <-- Cambiar al vano elegido (por defecto el 4: E3 - E4)

fprintf('--- SIMULACIÓN ANUAL WNETLAB (Vano %d: %s) ---\n', vano_sim, Tramo_T3(vano_sim));
fprintf('Introduce en WNetLab -> Fq = F0.01 = %.3f dB (con R0.01 = %.2f mm/h)\n', F001_T3(vano_sim), Rp_T3(vano_sim));

% <-- RELLENAR con las horas de lluvia intensa de cada mes [Ene, Feb, ..., Dic] obtenidas en WNetLab
horas_lluvia_mes = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];

% Fórmula del enunciado para comprobar que q(%) ~= 0.01%
q_simulado = sum((horas_lluvia_mes * 100) / 24) / 365.25;

fprintf('Horas totales de lluvia intensa al año : %.4f h\n', sum(horas_lluvia_mes));
fprintf('q estimado tras simular los 12 meses   : %.5f %% (objetivo teórico: 0.01000 %%)\n', q_simulado);