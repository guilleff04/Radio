function q = q_espacial(f_Hz, R001, k, alpha, Fq, theta_deg, h1, latitud_deg, h0_km)
% Q_LLUVIA_ESPACIAL Calcula el porcentaje de tiempo (q) de indisponibilidad
% por lluvia dado un desvanecimiento (Fq) para un radioenlace espacial.
%
% ENTRADAS:
%   f_Hz        : Frecuencia de trabajo en Hz.
%   R001        : Intensidad de lluvia superada el 0.01% del tiempo (mm/h).
%   k, alpha    : Parámetros UIT-R P.838.
%   Fq          : Desvanecimiento o margen dinámico por lluvia en dB.
%   theta_deg   : Elevación de la estación terrena en grados.
%   h1          : Altura de la estación terrena respecto al nivel del mar (metros).
%   latitud_deg : Latitud de la estación terrena en grados.
%   h0_km       : Altura media anual de la isoterma de 0ºC en km.
%
% SALIDA:
%   q           : Porcentaje de indisponibilidad (%).

    % Conversiones
    f_GHz = f_Hz / 1e9;
    h1 = h1 / 1000; % a km

    % 1. Calcular F0.01
    gamma_R = k * (R001 ^ alpha);
    hR = h0_km + 0.36; 
    Re = 8500; 
    
    if theta_deg >= 5
        Ls = (hR - h1) / sind(theta_deg);
    else
        Ls = 2 * (hR - h1) / (sqrt(sind(theta_deg)^2 + (2*(hR - h1))/Re) + sind(theta_deg));
    end
    LG = Ls * cosd(theta_deg);
    
    r001 = 1 / (1 + 0.78 * sqrt((LG * gamma_R) / f_GHz) - 0.38 * (1 - exp(-2 * LG)));
    zeta_deg = atand((hR - h1) / (LG * r001));
    
    if zeta_deg > theta_deg
        LR = (LG * r001) / cosd(theta_deg);
    else
        LR = (hR - h1) / sind(theta_deg);
    end
    
    if abs(latitud_deg) < 36
        epsilon = 36 - abs(latitud_deg);
    else
        epsilon = 0;
    end
    
    factor_rad = (31 * (1 - exp(-theta_deg / (1 + epsilon))) * sqrt(LR * gamma_R)) / (f_GHz^2) - 0.45;
    v001 = 1 / (1 + sqrt(sind(theta_deg)) * factor_rad);
    
    d_eff = LR * v001;
    F001 = gamma_R * d_eff;
    
    % Aviso sobre la suposición del modelo
    if abs(latitud_deg) < 36
        warning('Para resolver "q" analíticamente con el polinomio de 2º grado se asume beta=0 (apuntes).');
    end

    % 2. Polinomio de segundo grado: A*x^2 + B*x + C = 0
    A = 0.033;
    B = 0.655 + 0.1520 - 0.045 * log(F001);
    C = log(Fq) + 3.0163 - 1.2072 * log(F001);
    
    % 3. Resolver usando roots
    soluciones_x = roots([A, B, C]);
    
    % 4. Deshacer el cambio de variable (x = ln(q) -> q = exp(x))
    % Se toma el máximo de las soluciones devueltas por roots
    q = max(exp(soluciones_x));

    % Mostrar resultados
    fprintf('\n--- INDISPONIBILIDAD POR LLUVIA (ESPACIAL) ---\n');
    fprintf('Desvanecimiento (Fq)       : %.2f dB\n', Fq);
    fprintf('Desvanecimiento 0.01%%      : %.2f dB\n', F001);
    fprintf('Porcentaje de tiempo (q)   : %.6f %%\n', q);
    fprintf('----------------------------------------------\n');
end