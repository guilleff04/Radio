%Esta funcion calcula la perdida por reflecion o por difraccion por tierra esférica
function [Lad, caso, intermedios] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, K, epsilon_r, sigma, sigma_ee, pol)
    % Parámetros de entrada:
    % d: Distancia total entre antenas (m)
    % f: Frecuencia (Hz)
    % het1, het2: Alturas de las antenas (m)
    % ee_et1, ee_et2: Elevaciones del terreno en las bases de las antenas (m)
    % K: Factor de radio terrestre equivalente
    % epsilon_r: Permitividad relativa del terreno
    % sigma: Conductividad del terreno (S/m)
    % sigma_ee: Desviación típica de elevaciones del terreno en zona de reflexión (m)
    % pol: Polarización de la antena ('V' para vertical, 'H' para horizontal)

  
    RT= 6371000; % Radio de la Tierra (m)
    c_luz = 3e8;
    lambda = c_luz / f;
    f_MHz = f / 1e6;

    % Estructura para guardar resultados intermedios
    intermedios = struct();

    % 1. Distancia máxima al horizonte (LOS)
    d_et1 = sqrt(2 * K * RT * (het1 + ee_et1));
    d_et2 = sqrt(2 * K * RT * (het2 + ee_et2));
    d_maxLOS = d_et1 + d_et2;
    intermedios.d_maxLOS = d_maxLOS;

    % 2. Cálculo de d1 y d2 según el Modelo de Dos Rayos 
    p = (2/sqrt(3)) * sqrt(K * RT * (het1 + ee_et1 + het2 + ee_et2) + (d^2)/4);
    phi_rad = acos((2 * K * RT * abs(het1 + ee_et1 - het2 - ee_et2) * d) / (p^3));

    if (het1 + ee_et1) > (het2 + ee_et2)
        d1 = d/2 + p * cos((pi + phi_rad)/3);
        d2 = d - d1;
    else
        d2 = d/2 + p * cos((pi + phi_rad)/3);
        d1 = d - d2;
    end
    
    intermedios.d1 = d1;
    intermedios.d2 = d2;

    % Alturas ficticias (h')
    h_fic1 = het1 + ee_et1 - (d1^2)/(2 * K * RT);
    h_fic2 = het2 + ee_et2 - (d2^2)/(2 * K * RT);
    
    intermedios.h_fic1 = h_fic1;
    intermedios.h_fic2 = h_fic2;

    % Ángulo de reflexión
    varphi_rad = atan(h_fic1 / d1);
    varphi_mrad = varphi_rad * 1000;
    intermedios.varphi_mrad = varphi_mrad;

    % 3. Determinar el Caso de Propagación
    limite_angulo = (5400 / f_MHz)^(1/3);

    if d <= d_maxLOS && varphi_mrad >= limite_angulo
        caso = "Reflexion";
    elseif d <= d_maxLOS && varphi_mrad < limite_angulo
        caso = "Tierra esférica con desplazamiento negativo";
    else
        caso = "Tierra esférica con desplazamiento positivo";
    end

    % 4. Cálculos según el caso determinado
    if caso == "Reflexion"
        % Diferencia de caminos (Delta l)
        delta_l = (2 * h_fic1 * h_fic2) / d;
        intermedios.delta_l = delta_l;

        % Coeficiente de reflexión terrestre R
        epsilon_0 = epsilon_r - 1i * 60 * sigma * lambda;
        if upper(pol) == 'V'
            R = (epsilon_0 * sin(varphi_rad) - sqrt(epsilon_0 - cos(varphi_rad)^2)) / ...
                (epsilon_0 * sin(varphi_rad) + sqrt(epsilon_0 - cos(varphi_rad)^2));
        else % 'H'
            R = (sin(varphi_rad) - sqrt(epsilon_0 - cos(varphi_rad)^2)) / ...
                (sin(varphi_rad) + sqrt(epsilon_0 - cos(varphi_rad)^2));
        end
        intermedios.R_plano = R;

        % Factor de divergencia D (Las distancias deben estar en km y h_fic en m)
        d_km = d / 1000; 
        d1_km = d1 / 1000; 
        d2_km = d2 / 1000;
        D = (1 + (5 / (16 * K)) * (d1_km^2 * d2_km) / (d_km * h_fic1))^(-1/2);
        intermedios.D = D;

        % Factor de rugosidad gamma y coeficiente efectivo Re
        gamma = (4 * pi * sigma_ee * sin(varphi_rad)) / lambda;
        Re = R * D * exp(-(gamma^2)/2);
        
        intermedios.gamma = gamma;
        intermedios.Re = Re;

        % Cálculo final de pérdidas adicionales por reflexión
        Lad = -20 * log10(abs(1 + Re * exp(-1i * 2 * pi * delta_l / lambda)));

    else 
        % ---- DIFRACCIÓN POR TIERRA ESFÉRICA ----
        beta = 1; % Forzado según tu indicación
        
        % Cálculo del radio terrestre modificado "a"
        if d < d_maxLOS
            a = 0.5 * ( d / (sqrt(het1 + ee_et1) + sqrt(het2 + ee_et2)) )^2;
        else
            a = K * RT;
        end
        intermedios.a = a;

        % Parámetros X, Y1, Y2
        X = beta * (pi / (lambda * a^2))^(1/3) * d;
        Y1 = 2 * beta * (pi^2 / (lambda^2 * a))^(1/3) * (het1 + ee_et1);
        Y2 = 2 * beta * (pi^2 / (lambda^2 * a))^(1/3) * (het2 + ee_et2);
        
        intermedios.X = X;
        intermedios.Y1 = Y1;
        intermedios.Y2 = Y2;

        % Función de distancia F(X)
        if X >= 1.6
            FX = 11 + 10*log10(X) - 17.6 * X;
        else
            FX = -20 * log10(X) - 5.6488 * (X^1.425);
        end
        intermedios.FX = FX;

        % Función de altura G(Y)
        GY = @(Y) (beta*Y > 2) * (17.6 * sqrt(beta*Y - 1.1) - 5 * log10(beta*Y - 1.1) - 8) + ...
                  (beta*Y <= 2) * (20 * log10(beta*Y + 0.1 * (beta*Y)^3));

        GY1 = GY(Y1);
        GY2 = GY(Y2);
        intermedios.GY1 = GY1;
        intermedios.GY2 = GY2;

        % Cálculo de Lad y evaluación de v si es necesario
        if caso == "Tierra esférica con desplazamiento negativo"
            % Se evalúa v basándose en h_ficticias
            m_et1_et2 = (h_fic2 - h_fic1) / d;
            y_d1d2 = m_et1_et2 * d1 + h_fic1;
            c_d1d2 = -y_d1d2; % despejamiento c = -y en tierra esférica pura
            R1 = sqrt(lambda * (d1 * d2) / d);
            v = sqrt(2) * c_d1d2 / R1;
            
            intermedios.v = v;
            intermedios.c = c_d1d2;

            if v <= -0.78
                Lad = 0; % En este tramo no hay atenuación significativa
            else
                Lad = -FX - GY1 - GY2;
            end
        else
            % Tierra esférica con desplazamiento positivo
            Lad = -FX - GY1 - GY2;
        end
    end
end