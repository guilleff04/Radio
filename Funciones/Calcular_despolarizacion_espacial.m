function [XPD_U]=Calcular_despolarizacion_espacial(f, q, theta, F_q)

    switch q    %sigma en º
        case 1
            sigma = 0;
        case 0.1
            sigma = 5;
        case 0.01
            sigma = 10;
        case 0.001
            sigma = 15;
    end

    if (f>=6e9 && f<9e9)
        V = 30.8*f^(-0.21);
    elseif (f>=9e9 && f<20e9)
        V = 12.8*f^(0.19);
    elseif (f>=20e9 && f<40e9)
        V = 22.6;
    elseif (f>=40e9 && f<=55e9)
        V = 13*f^(0.15);
    end

    C_theta = -40*log10(cosd(theta));
    C_A = V*log10(F_q);
    C_sigma = 0.0053*sigma^2;

    if (f>=6e9 && f<9e9)
        C_f = 60*log10(f)-28.3;
    elseif (f>=9e9 && f<36e9)
        C_f = 26*log10(f)+4.1;
    elseif (f>=36e9 && f<=55e9)
        C_f = 35.9*log10(f)-11.3;
    end 

    XPD_U = C_f-C_A+15+C_theta+C_sigma;
    fprintf('XPD_U = %f dB\n', XPD_U);

end