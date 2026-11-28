function [N_diseno, N_min, Resumen, Rp] = calcular_vanos(f, d_total, G_ant, Lt, Ptx, TH, MTTR, MTBF, U_obj, lat_mid, lon_mid, k_H, alpha_H)
% CALCULAR_VANOS Realiza el estudio de viabilidad (TAREA 1) para 1 a 4 vanos equidistantes.
%
% Salidas:
%   N_diseno : Número de vanos teórico a diseñar (N_min + 1). Devuelve NaN si no cumple.
%   N_min    : Mínimo número de vanos que cumple U_total <= U_obj. Devuelve NaN si no cumple.
%   Resumen  : Tabla con el desglose de resultados para 1, 2, 3 y 4 vanos.
%   Rp       : Intensidad de precipitación R0.01 (mm/h) en el punto medio.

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

    fprintf('\n================ TAREA 1: ESTUDIO DE VIABILIDAD ================\n');
    disp(Resumen);

    % Regla del enunciado: si cumple con N vanos, el diseño teórico usa N + 1 vanos
    idx_ok = find(U_total <= U_obj, 1, 'first');
    if ~isempty(idx_ok)
        N_min    = vanos_vec(idx_ok);
        N_diseno = N_min + 1;
        fprintf('Mínimo de vanos que cumple objetivo (<= %.2f%%): %d vano(s).\n', U_obj, N_min);
        fprintf('Número de vanos teórico a diseñar (N + 1): %d vanos.\n\n', N_diseno);
    else
        N_min    = NaN;
        N_diseno = NaN;
        fprintf('Ninguna configuración de 1 a 4 vanos cumple el objetivo de %.2f%%.\n\n', U_obj);
    end
end