% Esta funcion calcula la perdida por reflexion o por difraccion por tierra esférica
function [Lad, caso] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, K, epsilon_r, sigma, sigma_ee, pol)
    % Parámetros de entrada:
    % d: Distancia total entre antenas (m)
    % f: Frecuencia (Hz)
    % het1, het2: Alturas de las antenas (m)
    % ee_et1, ee_et2: Elevaciones del terreno en las bases de las antenas (m)
    % K: Factor de radio terrestre equivalente
    % RT: Radio de la Tierra (m)
    % epsilon_r: Permitividad relativa del terreno
    % sigma: Conductividad del terreno (S/m)
    % sigma_ee: Desviación típica de elevaciones del terreno en zona de reflexión (m)
    % pol: Polarización de la antena ('V' para vertical, 'H' para horizontal)

    % Parámetros base
    RT = 6371000; % Radio de la Tierra (m)
    c_luz = 3e8;
    lambda = c_luz / f;
    f_MHz = f / 1e6;

    % 1. Distancia máxima al horizonte (LOS)
    d_et1 = sqrt(2 * K * RT * (het1 + ee_et1));
    d_et2 = sqrt(2 * K * RT * (het2 + ee_et2));
    d_maxLOS = d_et1 + d_et2;

    % 2. Cálculo de d1 y d2 según el Modelo de Dos Rayos 
    p = (2/sqrt(3)) * sqrt(K * RT * (het1 + ee_et1 + het2 + ee_et2) + (d^2)/4);
    phi = acos((2 * K * RT * abs(het1 + ee_et1 - het2 - ee_et2) * d) / (p^3));

    if (het1 + ee_et1) > (het2 + ee_et2)
        d1 = d/2 + p * cos((pi + phi)/3);
        d2 = d - d1;
    else
        d2 = d/2 + p * cos((pi + phi)/3);
        d1 = d - d2;
    end

    % Alturas ficticias (h')
    h_fic1 = het1 + ee_et1 - (d1^2)/(2 * K * RT);
    h_fic2 = het2 + ee_et2 - (d2^2)/(2 * K * RT);

    % Ángulo de incidencia (físico)
    ang_incidencia_rad = atan(h_fic1 / d1);
    ang_incidencia_mrad = ang_incidencia_rad * 1000;

    % 3. Determinar el Caso de Propagación
    limite_angulo = (5400 / f_MHz)^(1/3);

    if d <= d_maxLOS && ang_incidencia_mrad >= limite_angulo
        caso = "Reflexión";
    elseif d <= d_maxLOS && ang_incidencia_mrad < limite_angulo
        caso = "Tierra Esférica con despejamiento negativo (c < 0)";
    else
        caso = "Tierra Esférica con despejamiento positivo (c > 0)";
    end

    % 4. Cálculos según el caso determinado
    if caso == "Reflexión"
        % NUEVO: Cálculo geométrico exacto de diferencia de caminos
        delta_l = sqrt(d^2 + (h_fic1 + h_fic2)^2) - sqrt(d^2 + (h_fic1 - h_fic2)^2);
        
        epsilon_0 = epsilon_r - 1i * 60 * sigma * lambda;
        
        if upper(pol) == 'V'
            R = (epsilon_0 * sin(ang_incidencia_rad) - sqrt(epsilon_0 - cos(ang_incidencia_rad)^2)) / ...
                (epsilon_0 * sin(ang_incidencia_rad) + sqrt(epsilon_0 - cos(ang_incidencia_rad)^2));
        else % 'H'
            R = (sin(ang_incidencia_rad) - sqrt(epsilon_0 - cos(ang_incidencia_rad)^2)) / ...
                (sin(ang_incidencia_rad) + sqrt(epsilon_0 - cos(ang_incidencia_rad)^2));
        end

        d_km = d / 1000; 
        d1_km = d1 / 1000; 
        d2_km = d2 / 1000;
        D = (1 + (5 / (16 * K)) * (d1_km^2 * d2_km) / (d_km * h_fic1))^(-1/2);
        
        gamma = (4 * pi * sigma_ee * sin(ang_incidencia_rad)) / lambda;
        Re = R * D * exp(-(gamma^2)/2);
        
        %Lad pueden dar negativas ya que puede haber interferencia destructiva o constructiva
        Lad = -20 * log10(abs(1 + Re * exp(-1i * 2 * pi * delta_l / lambda)));
        
    else 
        % ---- DIFRACCIÓN POR TIERRA ESFÉRICA ----
        beta = 1; 
        
        if d < d_maxLOS
            a = 0.5 * ( d / (sqrt(het1 + ee_et1) + sqrt(het2 + ee_et2)) )^2;
        else
            a = K * RT;
        end

        % Parámetros X, Y1, Y2 verificados según UIT-R
        X = beta * (pi / (lambda * a^2))^(1/3) * d;
        Y1 = 2 * beta * (pi^2 / (lambda^2 * a))^(1/3) * (het1 + ee_et1);
        Y2 = 2 * beta * (pi^2 / (lambda^2 * a))^(1/3) * (het2 + ee_et2);
        
        % Evaluación robusta de F(X)
        if X >= 1.6
            FX = 11 + 10*log10(X) - 17.6 * X;
        else
            FX = -20 * log10(X) - 5.6488 * (X^1.425);
        end

        % Evaluación robusta de G(Y) (Definida como función local para evaluar Y1 e Y2 limpios)
        GY1 = calcular_GY(beta, Y1);
        GY2 = calcular_GY(beta, Y2);

        if caso == "Tierra Esférica con despejamiento negativo (c < 0)"
            m_et1_et2 = (h_fic2 - h_fic1) / d;
            y_d1d2 = m_et1_et2 * d1 + h_fic1;
            c_d1d2 = -y_d1d2; 
            R1 = sqrt(lambda * (d1 * d2) / d);
            v = sqrt(2) * c_d1d2 / R1;

            if v <= -0.78
                Lad = 0; 
            else
                Lad = (1 - (v / -0.78)) * (-FX - GY1 - GY2); 
            end
        else
            Lad = -FX - GY1 - GY2; 
            v = NaN; 
        end
    end

    % --- IMPRESIÓN POR PANTALLA ---
    disp('==================================================');
    disp('           ANÁLISIS DE PROPAGACIÓN                ');
    disp('==================================================');
    disp(['Distancia total (d)          : ', num2str(d / 1000), ' km']);
    disp(['Distancia máx LOS (d_maxLOS) : ', num2str(d_maxLOS / 1000), ' km']);
    disp(['Límite ángulo (mrad)         : ', num2str(limite_angulo)]);
    disp(['Ángulo Incidencia (mrad)     : ', num2str(ang_incidencia_mrad)]);
    disp('--------------------------------------------------');
    disp(['ESCENARIO DETECTADO: ', char(caso)]);
    disp('--------------------------------------------------');
    disp('--- Modelo de Dos Rayos ---');
    disp(['Distancia d1 (m)             : ', num2str(d1)]);
    disp(['Distancia d2 (m)             : ', num2str(d2)]);
    disp(['Altura ficticia Tx (h_fic1)  : ', num2str(h_fic1)]);
    disp(['Altura ficticia Rx (h_fic2)  : ', num2str(h_fic2)]);
    
    if caso == "Reflexión"
        disp('--- Parámetros de Reflexión ---');
        disp(['Diferencia caminos (delta_l) : ', num2str(delta_l)]);
        disp(['Coef. Reflexión plano (R)    : ', num2str(R)]);
        disp(['Factor Divergencia (D)       : ', num2str(D)]);
        disp(['Factor Rugosidad (gamma)     : ', num2str(gamma)]);
        disp(['Coef. Reflexión Efectivo (Re): ', num2str(Re)]);
    else
        disp('--- Parámetros de Tierra Esférica ---');
        disp(['Radio modificado (a)         : ', num2str(a)]);
        disp(['Parámetro de distancia (X)   : ', num2str(X)]);
        disp(['Parámetro de altura (Y1)     : ', num2str(Y1)]);
        disp(['Parámetro de altura (Y2)     : ', num2str(Y2)]);
        disp(['Función F(X)                 : ', num2str(FX)]);
        disp(['Función G(Y1)                : ', num2str(GY1)]);
        disp(['Función G(Y2)                : ', num2str(GY2)]);
        
        if caso == "Tierra Esférica con despejamiento negativo (c < 0)"
            disp(['Despejamiento (c)            : ', num2str(c_d1d2)]);
            disp(['Parámetro de difracción (v)  : ', num2str(v)]);
        end
    end
    
    disp('==================================================');
    disp([' PÉRDIDAS ADICIONALES (Lad) = ', num2str(Lad), ' dB']);
    disp('==================================================');
    
    % Función auxiliar para evaluar G(Y)
    function GY_val = calcular_GY(beta, Y)
        if beta * Y > 2
            GY_val = 17.6 * sqrt(beta * Y - 1.1) - 5 * log10(beta * Y - 1.1) - 8;
        else
            GY_val = 20 * log10(beta * Y + 0.1 * (beta * Y)^3);
        end

    end
end