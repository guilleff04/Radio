%Esta funcion calcula Latm y Lbf en condiciones normales
function [Lbf, Latm] = Calcular_Lb_std(d_m, f_Hz)
    % Constante de la velocidad de la luz en el vacio (m/s)
    c = 3e8; 
    
    % Calculo de la longitud de onda (m)
    lambda = c / f_Hz; 
    
    % 1. Perdidas en el espacio libre (Lbf) en lineal y en dB
    l_bf = (4 * pi * d_m / lambda)^2; 
    Lbf = 10 * log10(l_bf);
    
    % 2. Perdidas adicionales por gases (Latm) 
    % Valores fijos para atmosfera estandar 
    T_C = 15; %Temperatura
    P_hPa = 101300; %Presion
    rho_v_gm3 = 7.5; %Densidad del vapor de agua
    
    Latm = gaspl(d_m, f_Hz, T_C, P_hPa, rho_v_gm3);
    
    %Mostrar resultados
    disp(['Pérdidas en el espacio libre (Lbf): ', num2str(Lbf), ' dB']);
    disp(['Atenuación por gases (Latm): ', num2str(Latm), ' dB']);
    
end