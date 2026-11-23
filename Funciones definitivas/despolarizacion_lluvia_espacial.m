function XPD_ll = despolarizacion_lluvia_espacial(f, Fq, theta, q)
% DESPOLARIZACION_LLUVIA_ESPACIAL Calcula la discriminación por polarización
% cruzada debida a la lluvia (XPD_ll) en radioenlaces espaciales.
%
% ENTRADAS:
%   f     : Frecuencia de trabajo en Hz (rango válido: 6 a 55 GHz).
%   Fq    : Desvanecimiento copolar por lluvia en dB.
%   theta : Ángulo de elevación de la estación terrena en grados.
%   q     : Porcentaje de tiempo (%) [valores tabulados: 1, 0.1, 0.01, 0.001].
%
% SALIDA:
%   XPD_ll: Discriminación por polarización cruzada por lluvia en dB.

    f = f / 1e9; % Convertir frecuencia a GHz

    % Cálculo de Cf(f)
    if f >= 6 && f < 9
        Cf = 60 * log10(f) - 28.3;
    elseif f >= 9 && f < 36
        Cf = 26 * log10(f) + 4.1;
    elseif f >= 36 && f <= 55
        Cf = 35.9 * log10(f) - 11.3;
    else
        error('Frecuencia fuera del rango para Cf (6 a 55 GHz).');
    end
    
    % Cálculo de V(f)
    if f >= 6 && f < 9
        Vf = 30.8 * f^(-0.21);
    elseif f >= 9 && f < 20
        Vf = 12.8 * f^(0.19);
    elseif f >= 20 && f < 40
        Vf = 22.6;
    elseif f >= 40 && f <= 55
        Vf = 13 * f^(0.15);
    else
        error('Frecuencia fuera del rango para V(f) (6 a 55 GHz).');
    end
    
    % Cálculo de sigma
    if q == 1
        sigma = 0;
    elseif q == 0.1
        sigma = 5;
    elseif q == 0.01
        sigma = 10;
    elseif q == 0.001
        sigma = 15;
    else
        error('Valor de q no tabulado (usar 1, 0.1, 0.01, o 0.001).');
    end
    
    % Cálculos intermedios y XPD_ll final
    CA = Vf * log10(Fq);
    C_theta = -40 * log10(cosd(theta));
    C_sigma = 0.0053 * sigma^2;
    XPD_ll = Cf - CA + 15 + C_theta + C_sigma;
end