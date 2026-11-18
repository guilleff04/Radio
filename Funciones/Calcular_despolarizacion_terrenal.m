function [XPD_U]=Calcular_despolarizacion_terrenal(f, F_q)

    U = 15+30*log10(f*10^(-9)); % f en GHz

    if (f>=6e9 && f<20e9) % no son 6 son 8GHZ 6 para la PEI1
        V = 12.8*(f*10^(-9))^(0.19);
    elseif (f>=20e9 && f<35e9)
        V = 22.6;
    end

    XPD_U = U-V*log10(F_q);
    fprintf('XPD_U = %f dB\n', XPD_U);

end