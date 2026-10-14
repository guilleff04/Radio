function q = q_terrenal(f_Hz, d_m, R001, k, alpha, Fq)
% Q_LLUVIA_TERRENAL Calcula el porcentaje de tiempo (q) de indisponibilidad
% por lluvia dado un desvanecimiento (Fq) para un radioenlace terrenal.
%
% ENTRADAS:
%   f_Hz    : Frecuencia de trabajo en Hz.
%   d_m     : Distancia del enlace en metros.
%   R001    : Intensidad de lluvia superada el 0.01% del tiempo (mm/h).
%   k, alpha: Parámetros UIT-R P.838.
%   Fq      : Desvanecimiento o margen dinámico por lluvia en dB.
%
% SALIDA:
%   q       : Porcentaje de indisponibilidad (%).

    % Conversiones
    f_GHz = f_Hz / 1e9;
    d_km = d_m / 1000;

    % 1. Calcular F0.01
    gamma_R = k * (R001 ^ alpha);
    denominador = 0.477 * (d_km^0.633) * (R001^(0.073 * alpha)) * (f_GHz^0.123) - (10.579 * (1 - exp(-0.024 * d_km)));
    d_eff = d_km / denominador;
    F001 = gamma_R * d_eff;
    
    % 2. Coeficientes C0, C1, C2, C3
    if f_GHz >= 10
        C0 = 0.12 + 0.4 * log10((f_GHz / 10)^0.8);
    else
        C0 = 0.12;
    end
    
    C1 = (0.07^C0) * (0.12^(1 - C0));
    C2 = (0.855 * C0) + 0.546 * (1 - C0);
    C3 = (0.139 * C0) + 0.043 * (1 - C0);
    
    % 3. Polinomio de segundo grado: C3*x^2 + C2*x + log10(Fq/(F001*C1)) = 0
    coef_A = C3;
    coef_B = C2;
    coef_C = log10(Fq / (F001 * C1));
    
    % 4. Resolver usando roots
    soluciones_x = roots([coef_A, coef_B, coef_C]);
    
    % 5. Deshacer el cambio de variable (x = log10(q) -> q = 10^x)
    % Se toma el máximo de las soluciones devueltas por roots
    q = 10^(max(soluciones_x));

    % Mostrar resultados
    fprintf('\n--- INDISPONIBILIDAD POR LLUVIA (TERRENAL) ---\n');
    fprintf('Porcentaje de tiempo (q)   : %.6f %%\n', q);
    fprintf('----------------------------------------------\n');
end