function Fq = desv_lluvia_terrenal(f_Hz, d_m, R001, k, alpha, q)
% DESV_LLUVIA_TERRENAL Calcula el desvanecimiento por lluvia para el q% del tiempo
% en un radioenlace terrenal punto a punto.
%
% ENTRADAS:
%   f_Hz    : Frecuencia de trabajo en Hz.
%   d_m     : Distancia del enlace en metros.
%   R001    : Intensidad de lluvia superada el 0.01% del tiempo (mm/h).
%   k, alpha: Parámetros UIT-R P.838 de frecuencia y polarización.
%   q       : Porcentaje de tiempo de indisponibilidad (%).
%
% SALIDA:
%   Fq      : Desvanecimiento por lluvia en dB.

    % Conversiones
    f_GHz = f_Hz / 1e9;
    d_km = d_m / 1000;

    % Atenuación específica (gamma_R)
    gamma_R = k * (R001 ^ alpha);

    % PASO 3: Distancia efectiva (d_eff)
    denominador = 0.477 * (d_km^0.633) * (R001^(0.073 * alpha)) * (f_GHz^0.123) - (10.579 * (1 - exp(-0.024 * d_km)));
    d_eff = d_km / denominador;
    
    % PASO 4: Desvanecimiento superado el 0.01%
    F001 = gamma_R * d_eff;
    
    % PASO 5: Desvanecimiento para el q%
    if f_GHz >= 10
        C0 = 0.12 + 0.4 * log10((f_GHz / 10)^0.8);
    else
        C0 = 0.12;
    end
    
    C1 = (0.07^C0) * (0.12^(1 - C0));
    C2 = (0.855 * C0) + 0.546 * (1 - C0);
    C3 = (0.139 * C0) + 0.043 * (1 - C0);
    
    Fq = F001 * C1 * q^(-(C2 + C3 * log10(q)));

    % Mostrar resultados
    fprintf('\n--- DESVANECIMIENTO POR LLUVIA (TERRENAL) ---\n');
    fprintf('Distancia efectiva (d_eff) : %.4f km\n', d_eff);
    fprintf('Desvanecimiento 0.01%%      : %.3f dB\n', F001);
    fprintf('Desvanecimiento %.3f%%     : %.3f dB\n', q, Fq);
    fprintf('---------------------------------------------\n');
end