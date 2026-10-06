%Esta funcion calcula Latm y Lbf es condiciones normales
function [Lbf, Latm] = Calcular_Lb_std(lambda, d_m, f_Hz)
    
    % 1. Perdidas en el espacio libre (Lbf) en lineal y en dB
    l_bf = (4 * pi * d_m / lambda)^2; 
    Lbf = 10 * log10(l_bf);
    fprintf("Lbf = %d dB\n", Lbf);
    
    % 2. Perdidas adicionales por gases (Latm) 
    % Valores fijos para atmosfera estandar 
    T_C = 15; %Temperatura
    P_hPa = 101300; %Presion
    rho_v_gm3 = 7.5; %Densidad del vapor de agua
    
    if (f_Hz >= 1e9)
        Latm = gaspl(d_m, f_Hz, T_C, P_hPa, rho_v_gm3);
    else
        Latm = 0;
    end
    fprintf("Latm = %d dB\n", Latm);
end