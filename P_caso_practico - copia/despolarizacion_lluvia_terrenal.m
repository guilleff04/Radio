function XPD_ll = despolarizacion_lluvia_terrenal(f, Fq)
% DESPOLARIZACION_LLUVIA_TERRENAL Calcula la discriminación por polarización
% cruzada debida a la lluvia (XPD_ll) en radioenlaces terrenales.
%
% ENTRADAS:
%   f     : Frecuencia de trabajo en Hz (rango válido: 8 < f <= 35 GHz).
%   Fq    : Desvanecimiento por lluvia en dB.
%
% SALIDA:
%   XPD_ll: Discriminación por polarización cruzada por lluvia en dB.

    f = f / 1e9; % Convertir frecuencia a GHz
    U = 15 + 30 * log10(f);
    
    if f > 8 && f <= 20
        V = 12.8 * f^0.19;
    elseif f > 20 && f <= 35
        V = 22.6;
    else
        error('Frecuencia fuera de rango para V (debe estar entre 8 y 35 GHz).');
    end
    
    XPD_ll = U - V * log10(Fq);
end