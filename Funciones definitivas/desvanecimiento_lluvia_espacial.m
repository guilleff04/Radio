function Fq = desv_lluvia_espacial(f_Hz, R001, k, alpha, q, theta_deg, hnm_et1_m, latitud_deg, h0_km)
% DESV_LLUVIA_ESPACIAL Calcula el desvanecimiento por lluvia para el q% del tiempo
% en un radioenlace espacial (Tierra-Satélite).
%
% ENTRADAS:
%   f_Hz        : Frecuencia de trabajo en Hz.
%   R001        : Intensidad de lluvia superada el 0.01% del tiempo (mm/h).
%   k, alpha    : Parámetros UIT-R P.838 de frecuencia y polarización.
%   q           : Porcentaje de tiempo de indisponibilidad (%).
%   theta_deg   : Elevación de la estación terrena en grados.
%   hnm_et1_m   : Altura de la estación terrena respecto al nivel del mar (metros).
%   latitud_deg : Latitud de la estación terrena en grados.
%   h0_km       : Altura media anual de la isoterma de 0ºC en km.
%
% SALIDA:
%   Fq          : Desvanecimiento por lluvia en dB.

    % Conversiones
    f_GHz = f_Hz / 1e9;
    hnm_et1 = hnm_et1_m / 1000; % a km

    % Atenuación específica
    gamma_R = k * (R001 ^ alpha);

    % PASO 3: Altura de la lluvia y longitudes
    hR = h0_km + 0.36; 
    Re = 8500; % Radio efectivo terrestre aproximado para propagación lluvia (km)
    
    if theta_deg >= 5
        Ls = (hR - hnm_et1) / sind(theta_deg);
    else
        Ls = 2 * (hR - hnm_et1) / (sqrt(sind(theta_deg)^2 + (2*(hR - hnm_et1))/Re) + sind(theta_deg));
    end
    LG = Ls * cosd(theta_deg);
    
    % Factor de ajuste horizontal
    r001 = 1 / (1 + 0.78 * sqrt((LG * gamma_R) / f_GHz) - 0.38 * (1 - exp(-2 * LG)));
    
    % Condición del ángulo
    zeta_deg = atand((hR - hnm_et1) / (LG * r001));
    
    if zeta_deg > theta_deg
        LR = (LG * r001) / cosd(theta_deg);
    else
        LR = (hR - hnm_et1) / sind(theta_deg);
    end
    
    % Factor de reducción vertical
    if abs(latitud_deg) < 36
        epsilon = 36 - abs(latitud_deg);
    else
        epsilon = 0;
    end
    
    factor_rad = (31 * (1 - exp(-theta_deg / (1 + epsilon))) * sqrt(LR * gamma_R)) / (f_GHz^2) - 0.45;
    v001 = 1 / (1 + sqrt(sind(theta_deg)) * factor_rad);
    
    d_eff = LR * v001;
    
    % PASO 4: Desvanecimiento superado el 0.01%
    F001 = gamma_R * d_eff;
    
    % PASO 5: Desvanecimiento para el q%
    if q >= 1 || abs(latitud_deg) >= 36
        beta = 0;
    elseif q < 1 && abs(latitud_deg) < 36 && theta_deg >= 25
        beta = -0.005 * (abs(latitud_deg) - 36);
    else
        beta = -0.005 * (abs(latitud_deg) - 36) + 1.8 - 4.25 * sind(theta_deg);
    end
    
    % MATLAB usa log() para el logaritmo neperiano (ln)
    exponente = -(0.655 + 0.033 * log(q) - 0.045 * log(F001) - beta * (1 - q) * sind(theta_deg));
    Fq = F001 * (q / 0.01)^exponente;

    % Mostrar resultados
    fprintf('\n--- DESVANECIMIENTO POR LLUVIA (ESPACIAL) ---\n');
    fprintf('Altura de la lluvia (hR)   : %.4f km\n', hR);
    fprintf('Distancia efectiva (d_eff) : %.4f km\n', d_eff);
    fprintf('Desvanecimiento 0.01%%      : %.3f dB\n', F001);
    fprintf('Desvanecimiento %.3f%%     : %.3f dB\n', q, Fq);
    fprintf('---------------------------------------------\n');
end