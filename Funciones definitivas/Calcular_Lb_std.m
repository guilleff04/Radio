function [Lbf, Latm] = Calcular_Lb_std(d, f)
% Calcular_Lb_std: Calcula las pérdidas básicas en espacio libre (Lbf) y las
% pérdidas por atenuación atmosférica (Latm) en condiciones de atmósfera estándar.
%
% Entradas:
%   d    - Distancia del radioenlace entre estaciones (m)
%   f    - Frecuencia de operación (Hz)
%
% Salidas:
%   Lbf  - Pérdidas básicas de propagación en espacio libre (dB)
%   Latm - Pérdidas adicionales por absorción de gases atmosféricos (dB)

    % Cálculo de la longitud de onda
    c = 3e8;                          % Velocidad de la luz (m/s)
    lambda = c / f;                   % Longitud de onda (m)
    
    % 1. Pérdidas básicas en espacio libre (Lbf)
    l_bf = (4 * pi * d / lambda)^2;   % Pérdidas en unidades lineales (adimensional)
    Lbf = 10 * log10(l_bf);           % Conversión a decibelios (dB)
    
    % 2. Pérdidas adicionales por gases atmosféricos (Latm)
    % Parámetros fijos para atmósfera estándar según UIT-R
    T_C = 15;                         % Temperatura ambiente (°C)
    P_Pa = 101300;                    % Presión atmosférica (Pa) [equivale a 1013 hPa]
    rho_v_gm3 = 7.5;                  % Densidad de vapor de agua (g/m^3)
    
    % Cálculo mediante la función gaspl (requiere d en m, f en Hz y presión en Pa)
    Latm = gaspl(d, f, T_C, P_Pa, rho_v_gm3);
end