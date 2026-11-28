function [d, lat_mid_vanos, lon_mid_vanos, ee_estaciones, Ldif_T2] = representacion(f, G_ant, Lt, Ptx, TH, lambda, R, K, h_antenas)
% REPRESENTACION Realiza la TAREA 2 (perfiles, Fresnel, difracción y gráficas)
% para el enlace Alicante (ET1) -> RA1 -> RA2 -> Villena (ET2).
%
% Salidas:
%   d             : Vector de distancias entre estaciones desde Alicante (km) [1x3]
%   lat_mid_vanos : Vector de latitudes medias de cada vano (grados) [1x3]
%   lon_mid_vanos : Vector de longitudes medias de cada vano (grados) [1x3]
%   ee_estaciones : Vector de elevaciones del terreno de las 4 estaciones (m) [1x4]
%   Ldif_T2       : (Opcional) Pérdidas por difracción en cada vano (dB) [1x3]

    % Alturas de antena por defecto (m) si no se pasan como argumento
    if nargin < 9 || isempty(h_antenas)
        h_antenas = [10, 10, 10, 10]; % [ET1, RA1, RA2, ET2]
    end

    % --- Coordenadas de las estaciones (grados, minutos, segundos) ---
    % 1. Alicante (ET1)
    lat_et1grados = 38;  lat_et1minutos = 20;  lat_et1segundos = 56.64;
    lon_et1grados = -0;  lon_et1minutos = -39; lon_et1segundos = -7.87;

    % 2. RA1
    lat_ra1grados = 38;  lat_ra1minutos = 26;  lat_ra1segundos = 56.83;
    lon_ra1grados = -0;  lon_ra1minutos = -43; lon_ra1segundos = -35.63;

    % 3. RA2
    lat_ra2grados = 38;  lat_ra2minutos = 32;  lat_ra2segundos = 18.25;
    lon_ra2grados = -0;  lon_ra2minutos = -51; lon_ra2segundos = -8.48;

    % 4. Villena (ET2)
    lat_et2grados = 38;  lat_et2minutos = 38;  lat_et2segundos = 20.87;
    lon_et2grados = -0;  lon_et2minutos = -51; lon_et2segundos = -6.98;

    % --- Conversión a grados decimales ---
    lat_et1 = lat_et1grados + (lat_et1minutos/60) + (lat_et1segundos/3600);
    lon_et1 = lon_et1grados + (lon_et1minutos/60) + (lon_et1segundos/3600);

    lat_ra1 = lat_ra1grados + (lat_ra1minutos/60) + (lat_ra1segundos/3600);
    lon_ra1 = lon_ra1grados + (lon_ra1minutos/60) + (lon_ra1segundos/3600);

    lat_ra2 = lat_ra2grados + (lat_ra2minutos/60) + (lat_ra2segundos/3600);
    lon_ra2 = lon_ra2grados + (lon_ra2minutos/60) + (lon_ra2segundos/3600);

    lat_et2 = lat_et2grados + (lat_et2minutos/60) + (lat_et2segundos/3600);
    lon_et2 = lon_et2grados + (lon_et2minutos/60) + (lon_et2segundos/3600);

    % --- Agrupación de estaciones (4 estaciones = 3 vanos) ---
    nombres_T2 = {'Alicante (ET1)', 'RA1', 'RA2', 'Villena (ET2)'};
    lat_T2     = [lat_et1, lat_ra1, lat_ra2, lat_et2];
    lon_T2     = [lon_et1, lon_ra1, lon_ra2, lon_et2];

    n_vanos_T2 = length(nombres_T2) - 1;

    % Prealocación de salidas
    d             = zeros(1, n_vanos_T2);
    lat_mid_vanos = zeros(1, n_vanos_T2);
    lon_mid_vanos = zeros(1, n_vanos_T2);
    ee_estaciones = zeros(1, length(nombres_T2));
    Ldif_T2       = zeros(1, n_vanos_T2);

    fprintf('\n================ TAREA 2 (3 VANOS): PERFILES, DIFRACCIÓN Y VIABILIDAD ================\n');

    for i = 1:n_vanos_T2
        est1 = nombres_T2{i};
        est2 = nombres_T2{i+1};
        h1   = h_antenas(i);
        h2   = h_antenas(i+1);

        % Coordenadas del punto medio del vano i (grados decimales)
        lat_mid_vanos(i) = (lat_T2(i) + lat_T2(i+1)) / 2;
        lon_mid_vanos(i) = (lon_T2(i) + lon_T2(i+1)) / 2;

        % --- 1. Generación de estaciones Tx y Rx del vano i ---
        tx_vano = txsite('Name', est1, ...
            'Latitude', lat_T2(i), ...
            'Longitude', lon_T2(i), ...
            'Antenna', 'isotropic', ...
            'AntennaAngle', 0, ...
            'AntennaHeight', h1, ...
            'SystemLoss', Lt, ...
            'TransmitterFrequency', f, ...
            'TransmitterPower', 10^((Ptx + G_ant - Lt)/10) * 1e-3);

        rx_vano = rxsite('Name', est2, ...
            'Latitude', lat_T2(i+1), ...
            'Longitude', lon_T2(i+1), ...
            'Antenna', 'isotropic', ...
            'AntennaAngle', 0, ...
            'AntennaHeight', h2, ...
            'SystemLoss', Lt, ...
            'ReceiverSensitivity', TH);

        % --- 2. Extracción del perfil de elevaciones del terreno ---
        [lats, lons] = sampleGreatCircle(tx_vano, rx_vano, 10);
        rxaux = rxsite('Latitude', lats(1:end), 'Longitude', lons(1:end), 'Antenna', 'isotropic');
        d1km  = distance(tx_vano, rxaux, 'geodesic') / 1000;
        ee    = elevation(rxaux); % Cotas del terreno sobre el nivel del mar (m)

        d1km = d1km(:);
        ee   = ee(:);

        % Guardar distancia del vano (km) y elevaciones de las estaciones (m)
        d_vano_km = d1km(end);
        d(i)      = d_vano_km;
        if i == 1
            ee_estaciones(1) = ee(1);
        end
        ee_estaciones(i+1) = ee(end);

        % --- 3. Distancias del perfil y factor k_99.9 (Paso 2, UIT-R P.530) ---
        d1m      = d1km * 1000;
        d_perfil = d1m(end);
        d2m      = d_perfil - d1m;
        idx_int  = 2:(length(d1m) - 1);

        k_999 = 157 / (144 + (2670 / d_vano_km));

        % --- 4. Flecha terrestre (curvatura) para k = 4/3 y k_99.9 ---
        b_43        = (d1m .* d2m) / (2 * K * R);
        b_999       = (d1m .* d2m) / (2 * k_999 * R);
        terreno_43  = ee + b_43;
        terreno_999 = ee + b_999;

        % --- 5. Rayo directo (LoS) con las alturas actuales ---
        m_rayo = (h2 + ee(end) - h1 - ee(1)) / d_perfil;
        y_rayo = m_rayo * d1m + (h1 + ee(1));

        % --- 6. Primera Zona de Fresnel (R1) y umbral sin difracción (-0.55*R1) ---
        R1          = sqrt(lambda * ((d1m .* d2m) ./ d_perfil));
        fresnel_sup = y_rayo + R1;
        fresnel_inf = y_rayo - R1;
        fresnel_055 = y_rayo - 0.55 * R1;

        % --- 7. Pérdidas por difracción con Calcular_Ldifraccion (K = 4/3) ---
        Ldif_v     = Calcular_Ldifraccion(d1m(idx_int), ee(1), ee(end), ee(idx_int), d_perfil, f, h1, h2, K);
        Ldif_T2(i) = Ldif_v;

        % --- 8. Comprobación de despejamiento y viabilidad sin Ldif ---
        margen_paso1 = min(fresnel_inf - terreno_43);
        margen_paso3 = min(y_rayo - terreno_999);
        sin_Ldif     = (Ldif_v <= 1e-3);
        cumple_UIT   = (margen_paso1 >= 0) && (margen_paso3 >= 0);

        if sin_Ldif && cumple_UIT
            estado_txt   = 'VIABLE SIN Ldif';
            color_titulo = [0, 0.5, 0];
        elseif sin_Ldif
            estado_txt   = 'SIN Ldif (Revisar márgenes UIT-R)';
            color_titulo = [0.85, 0.45, 0];
        else
            estado_txt   = sprintf('NO VIABLE (Ldif = %.2f dB)', Ldif_v);
            color_titulo = [0.8, 0, 0];
        end

        % --- 9. Cálculo orientativo de alturas óptimas (UIT-R P.530: barrido 10:5:60 m) ---
        h_grid  = 10:5:60;
        d1_int  = d1m(idx_int);
        d2_int  = d2m(idx_int);
        Hreq_p1 = terreno_43(idx_int) + R1(idx_int);
        Hreq_p3 = terreno_999(idx_int);

        h2_A_p1 = zeros(size(h_grid));
        h2_A_p3 = zeros(size(h_grid));
        for idx_h = 1:length(h_grid)
            h1_c = h_grid(idx_h);
            h2_A_p1(idx_h) = max(10, max((d_perfil ./ d1_int) .* (Hreq_p1 - (ee(1) + h1_c) .* (d2_int / d_perfil)) - ee(end)));
            h2_A_p3(idx_h) = max(10, max((d_perfil ./ d1_int) .* (Hreq_p3 - (ee(1) + h1_c) .* (d2_int / d_perfil)) - ee(end)));
        end
        h2_A_p4 = max(h2_A_p1, h2_A_p3);

        h1_B_p1 = zeros(size(h_grid));
        h1_B_p3 = zeros(size(h_grid));
        for idx_h = 1:length(h_grid)
            h2_c = h_grid(idx_h);
            h1_B_p1(idx_h) = max(10, max((d_perfil ./ d2_int) .* (Hreq_p1 - (ee(end) + h2_c) .* (d1_int / d_perfil)) - ee(1)));
            h1_B_p3(idx_h) = max(10, max((d_perfil ./ d2_int) .* (Hreq_p3 - (ee(end) + h2_c) .* (d1_int / d_perfil)) - ee(1)));
        end
        h1_B_p4 = max(h1_B_p1, h1_B_p3);

        cand_h1    = [h_grid,  h1_B_p4];
        cand_h2    = [h2_A_p4, h_grid];
        cand_p1_h1 = [h_grid,  h1_B_p1];  cand_p1_h2 = [h2_A_p1, h_grid];
        cand_p3_h1 = [h_grid,  h1_B_p3];  cand_p3_h2 = [h2_A_p3, h_grid];

        validos = (cand_h1 <= 60) & (cand_h2 <= 60);

        % --- 10. Balance en CN del vano ---
        [Lbf_v, Latm_v] = Calcular_Lb_std(d_vano_km * 1e3, f);
        Prx_CN_sin_dif  = Ptx - Lt + G_ant - (Lbf_v + Latm_v) + G_ant - Lt;
        Prx_CN_con_dif  = Prx_CN_sin_dif - Ldif_v;

        % --- 11. Resultados por consola ---
        fprintf('Vano %d: %s -> %s | d = %.2f km | k_99.9 = %.3f | [%s]\n', ...
            i, est1, est2, d_vano_km, k_999, estado_txt);
        fprintf('  - Cotas del terreno         : ee1 = %.2f m | ee2 = %.2f m\n', ee(1), ee(end));
        fprintf('  - Alturas actuales          : h1 = %.1f m | h2 = %.1f m\n', h1, h2);
        fprintf('  - Margen Paso 1 (k=4/3, R1) : %+.2f m\n', margen_paso1);
        fprintf('  - Margen Paso 3 (k99.9, 0)  : %+.2f m\n', margen_paso3);
        fprintf('  - Pérdidas difracción (4/3) : Ldif = %.2f dB\n', Ldif_v);
        fprintf('  - Prx_CN (con Ldif actual)  : %.2f dBm (sin difracción: %.2f dBm)\n', Prx_CN_con_dif, Prx_CN_sin_dif);

        if any(validos)
            sumas = cand_h1 + cand_h2;
            sumas(~validos) = inf;
            [~, idx_opt] = min(sumas);
            fprintf('  - Óptimo UIT-R (10-60 m)    : h1 = %.2f m, h2 = %.2f m (Paso 1: [%.2f, %.2f] | Paso 3: [%.2f, %.2f])\n\n', ...
                cand_h1(idx_opt), cand_h2(idx_opt), ...
                cand_p1_h1(idx_opt), cand_p1_h2(idx_opt), ...
                cand_p3_h1(idx_opt), cand_p3_h2(idx_opt));
        else
            fprintf('  - Óptimo UIT-R (10-60 m)    : NO hay solución con ambas antenas <= 60 m.\n\n');
        end

        % --- 12. Gráfica del perfil del vano ---
        figure(i);
        set(gcf, 'Name', sprintf('Vano %d: %s - %s', i, est1, est2), 'Color', 'w');
        hold on; grid on;

        plot(d1km, ee,          'Color', [0.6 0.6 0.6], 'LineStyle', '--', 'LineWidth', 1.0, 'DisplayName', 'Terreno real (ee)');
        plot(d1km, terreno_43,  'k-', 'LineWidth', 1.4, 'DisplayName', 'Terreno (k = 4/3)');
        plot(d1km, terreno_999, 'g-', 'LineWidth', 1.8, 'DisplayName', sprintf('Terreno (k_{99.9} = %.2f)', k_999));
        plot(d1km, y_rayo,      'b-', 'LineWidth', 1.8, 'DisplayName', 'Rayo directo (LoS)');
        plot(d1km, fresnel_sup, 'r-', 'LineWidth', 1.2, 'DisplayName', '1ª Zona de Fresnel (\pm R_1)');
        plot(d1km, fresnel_inf, 'r-', 'LineWidth', 1.2, 'HandleVisibility', 'off');
        plot(d1km, fresnel_055, 'm-', 'LineWidth', 1.2, 'DisplayName', '-0.55 \cdot R_1 (límite L_{dif}=0)');

        xlabel('Distancia (km)');
        ylabel('Elevación (m)');
        title({sprintf('Vano %d: %s (h=%.1fm) - %s (h=%.1fm) | d = %.2f km', i, est1, h1, est2, h2, d_vano_km), ...
               estado_txt}, 'Color', color_titulo, 'FontWeight', 'bold');
        legend('Location', 'best');
        axis([0, d1km(end), min([ee; fresnel_inf]) - 30, max([terreno_999; fresnel_sup]) + 30]);
        hold off;
    end
end