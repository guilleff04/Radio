function [Prx_CN, MD, q_teorica, q_sim, U_teorica, U_sim] = calcular_indisponibilidad(f, Ptx, Lt, G_ant, TH, d_vanos, lat_mid_vanos, lon_mid_vanos, horas_lluvia)
% CALCULAR_INDISPONIBILIDAD Realiza la TAREA 3 (calidad teórica y simulada en WNetLab).
%
% Entradas:
%   d_vanos       : Vector de distancias de cada vano en km [1x3]
%   lat_mid_vanos : Vector de latitudes medias de cada vano en grados [1x3]
%   lon_mid_vanos : Vector de longitudes medias de cada vano en grados [1x3]
%   horas_lluvia  : Matriz [3x12] con las horas de lluvia intensa por mes de cada vano (WNetLab)
%
% Salidas:
%   Prx_CN    : Potencia recibida en CN para cada vano (dBm) [1x3]
%   MD        : Margen dinámico para cada vano (dB) [1x3]
%   q_teorica : Indisponibilidad teórica por lluvia de cada vano (%) [1x3]
%   q_sim     : Indisponibilidad simulada por lluvia de cada vano (%) [1x3]
%   U_teorica : Indisponibilidad total teórica del enlace (%)
%   U_sim     : Indisponibilidad total simulada del enlace (%)

    % Fiabilidad de equipos
    MTTR  = 24;               % horas (Alcatel-Lucent 9500)
    MTBF  = 20 * 365.25 * 24; % 20 años en horas (175320 h)
    U_obj = 0.5;              % Objetivo de indisponibilidad total (%)

    % --- Parámetros de lluvia (UIT-R P.837 y P.838 a 23 GHz, Pol. Horizontal) ---
    p       = 0.01;
    k_H     = 0.1286;
    alpha_H = 1.0214;

    n_vanos = length(d_vanos);

    % Prealocación de vectores por vano
    Lb        = zeros(1, n_vanos);
    Prx_CN    = zeros(1, n_vanos);
    MD        = zeros(1, n_vanos);
    R001      = zeros(1, n_vanos);
    q_teorica = zeros(1, n_vanos);
    q_sim     = zeros(1, n_vanos);

    % --- Bucle de cálculo por vano ---
    for v = 1:n_vanos
        d_m = d_vanos(v) * 1e3; % Conversión de km a metros

        [Lbf, Latm] = Calcular_Lb_std(d_m, f);
        Lb(v)       = Lbf + Latm; % Pérdidas básicas para cada vano
        Prx_CN(v)   = Ptx - Lt + G_ant - Lb(v) + G_ant - Lt; % Potencia recibida en CN
        MD(v)       = Prx_CN(v) - TH; % Margen dinámico para cada vano

        [R001(v), ~, ~, ~, ~] = itur_p0837_7_annex1(p, lat_mid_vanos(v), lon_mid_vanos(v), 0);

        if MD(v) > 0
            q_teorica(v) = q_terrenal(f, d_m, R001(v), k_H, alpha_H, MD(v));
        else
            q_teorica(v) = 100;
            warning('El Vano %d tiene margen negativo (MD = %.2f dB <= 0).', v, MD(v));
        end

        % Indisponibilidad simulada en WNetLab para el vano v
        q_sim(v) = sum((horas_lluvia(v, :) * 100) / 24) / 365.25;
    end

    % --- Indisponibilidad por equipos y totales ---
    U_eq      = 4 * (MTTR * 100) / (MTBF + MTTR);
    q_tot_teo = sum(q_teorica);
    q_tot_sim = sum(q_sim);

    U_teorica = q_tot_teo + U_eq;
    U_sim     = q_tot_sim + U_eq;

    % --- Salida por pantalla ---
    fprintf('\n================ RESULTADOS TEÓRICOS ================\n');
    for v = 1:n_vanos
        fprintf('q Vano %d         : %.6f %%\n', v, q_teorica(v));
    end
    fprintf('q total teórica  : %.6f %%\n', q_tot_teo);
    fprintf('U total teórica  : %.6f %% (Objetivo <= %.2f %%)\n', U_teorica, U_obj);

    fprintf('\n================ RESULTADOS SIMULADOS ===============\n');
    for v = 1:n_vanos
        fprintf('q Vano %d         : %.6f %%\n', v, q_sim(v));
    end
    fprintf('q total simulada : %.6f %%\n', q_tot_sim);
    fprintf('U total simulada : %.6f %% (Objetivo <= %.2f %%)\n\n', U_sim, U_obj);
end
