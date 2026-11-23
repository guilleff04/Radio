function [Lad, caso] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, K, epsilon_r, sigma, sigma_ee, pol)
% Calcular_Lreflexion: Calcula las pérdidas adicionales (Lad) por reflexión
% en tierra curva o por difracción por tierra esférica (según UIT-R).
%
% Entradas:
%   d         - Distancia total entre las estaciones 1 y 2 (m)
%   f         - Frecuencia de operación (Hz)
%   het1      - Altura de la antena 1 sobre el terreno (m)
%   ee_et1    - Elevación del terreno en la base de la antena 1 (m)
%   het2      - Altura de la antena 2 sobre el terreno (m)
%   ee_et2    - Elevación del terreno en la base de la antena 2 (m)
%   K         - Factor de radio terrestre equivalente (adimensional, ej: 4/3)
%   epsilon_r - Permitividad relativa del terreno (adimensional)
%   sigma     - Conductividad eléctrica del terreno (S/m)
%   sigma_ee  - Desviación típica de las irregularidades del terreno en la zona de reflexión (m)
%   pol       - Polarización de la antena ('V' para vertical, 'H' para horizontal)
%
% Salidas:
%   Lad       - Pérdidas adicionales de propagación (dB) [pueden ser negativas si hay interferencia constructiva]
%   caso      - Texto (string) indicando el escenario de propagación detectado

    % Parámetros base
    RT = earthRadius('meters');               % Radio real de la Tierra (m)                
    lambda = 3e8 / f;                         % Longitud de onda (m)
    f_MHz = f / 1e6;                          % Frecuencia en MHz (para el criterio de ángulo límite)

    % 1. Distancia máxima al horizonte radioeléctrico (LOS)
    d_et1 = sqrt(2 * K * RT * (het1 + ee_et1));
    d_et2 = sqrt(2 * K * RT * (het2 + ee_et2));
    d_maxLOS = d_et1 + d_et2;

    % 2. Punto de reflexión (d1, d2) y alturas ficticias según el Modelo de Dos Rayos
    p = (2 / sqrt(3)) * sqrt(K * RT * (het1 + ee_et1 + het2 + ee_et2) + (d^2) / 4);
    phi = acos((2 * K * RT * abs(het1 + ee_et1 - het2 - ee_et2) * d) / (p^3));

    % Asigna la mayor distancia parcial a la estación con mayor altura total
    if (het1 + ee_et1) > (het2 + ee_et2)
        d1 = d/2 + p * cos((pi + phi) / 3);
        d2 = d - d1;
    else
        d2 = d/2 + p * cos((pi + phi) / 3);
        d1 = d - d2;
    end

    % Alturas efectivas respecto al plano tangente en el punto de reflexión (m)
    h_fic1 = het1 + ee_et1 - (d1^2) / (2 * K * RT);
    h_fic2 = het2 + ee_et2 - (d2^2) / (2 * K * RT);

    % Ángulo de incidencia físico (rad y mrad)
    ang_incidencia_rad = atan(h_fic1 / d1);
    ang_incidencia_mrad = ang_incidencia_rad * 1000;

    % 3. Clasificación del escenario de propagación
    limite_angulo = (5400 / f_MHz)^(1/3);     % Ángulo límite de validez del modelo de reflexión (mrad)

    if d <= d_maxLOS && ang_incidencia_mrad >= limite_angulo
        caso = "Reflexión";
    elseif d <= d_maxLOS && ang_incidencia_mrad < limite_angulo
        caso = "Tierra Esférica con despejamiento negativo (c < 0)";
    else
        caso = "Tierra Esférica con despejamiento positivo (c > 0)";
    end

    % 4. Cálculo de pérdidas adicionales (Lad) según el escenario
    if caso == "Reflexión"
        % --- MODELO DE REFLEXIÓN (DOS RAYOS) ---
        % Diferencia geométrica de caminos entre rayo reflejado y rayo directo (m)
        delta_l = sqrt(d^2 + (h_fic1 + h_fic2)^2) - sqrt(d^2 + (h_fic1 - h_fic2)^2);
        
        % Permitividad compleja del terreno
        epsilon_0 = epsilon_r - 1i * 60 * sigma * lambda;
        
        % Coeficiente de reflexión de Fresnel (R) según la polarización
        if upper(pol) == 'V'
            R = (epsilon_0 * sin(ang_incidencia_rad) - sqrt(epsilon_0 - cos(ang_incidencia_rad)^2)) / ...
                (epsilon_0 * sin(ang_incidencia_rad) + sqrt(epsilon_0 - cos(ang_incidencia_rad)^2));
        else % Polarización horizontal ('H')
            R = (sin(ang_incidencia_rad) - sqrt(epsilon_0 - cos(ang_incidencia_rad)^2)) / ...
                (sin(ang_incidencia_rad) + sqrt(epsilon_0 - cos(ang_incidencia_rad)^2));
        end

        % Factor de divergencia por curvatura terrestre (D)
        d_km = d / 1000; 
        d1_km = d1 / 1000; 
        d2_km = d2 / 1000;
        D = (1 + (5 / (16 * K)) * (d1_km^2 * d2_km) / (d_km * h_fic1))^(-1/2);
        
        % Factor de rugosidad superficial (gamma) y coeficiente de reflexión efectivo (Re)
        gamma = (4 * pi * sigma_ee * sin(ang_incidencia_rad)) / lambda;
        Re = R * D * exp(-(gamma^2) / 2);
        
        % Pérdidas adicionales por interferencia entre rayo directo y reflejado (dB)
        Lad = -20 * log10(abs(1 + Re * exp(-1i * 2 * pi * delta_l / lambda)));
        
    else 
        % --- MODELO DE DIFRACCIÓN POR TIERRA ESFÉRICA (UIT-R) ---
        beta = 1; 
        
        % Radio terrestre equivalente ajustado según si existe visión directa (LOS) o no
        if d < d_maxLOS
            a = 0.5 * (d / (sqrt(het1 + ee_et1) + sqrt(het2 + ee_et2)))^2;
        else
            a = K * RT;
        end

        % Parámetros normalizados de distancia (X) y alturas (Y1, Y2)
        X  = beta * (pi / (lambda * a^2))^(1/3) * d;
        Y1 = 2 * beta * (pi^2 / (lambda^2 * a))^(1/3) * (het1 + ee_et1);
        Y2 = 2 * beta * (pi^2 / (lambda^2 * a))^(1/3) * (het2 + ee_et2);
        
        % Función de distancia F(X)
        if X >= 1.6
            FX = 11 + log10(X) - 17.6 * X;
        else
            FX = -20 * log10(X) - 5.6488 * (X^1.425);
        end

        % Funciones de ganancia de altura G(Y1) y G(Y2)
        GY1 = calcular_GY(beta, Y1);
        GY2 = calcular_GY(beta, Y2);

        if caso == "Tierra Esférica con despejamiento negativo (c < 0)"
            % Enlace dentro de LOS pero con ángulo rasante: se interpola según v
            m_et1_et2 = (h_fic2 - h_fic1) / d;
            y_d1d2 = m_et1_et2 * d1 + h_fic1;
            c_d1d2 = -y_d1d2; 
            R1 = sqrt(lambda * (d1 * d2) / d);
            v = sqrt(2) * c_d1d2 / R1;

            if v <= -0.78
                Lad = 0; % Despejamiento suficiente: pérdidas despreciables
            else
                Lad = (1 - (v / -0.78)) * (-FX - GY1 - GY2); 
            end
        else
            % Enlace más allá del horizonte (transhorizonte): difracción completa
            Lad = -FX - GY1 - GY2; 
        end
    end
    
    % --- Función auxiliar local para calcular G(Y) ---
    function GY_val = calcular_GY(beta_val, Y_val)
        if beta_val * Y_val > 2
            GY_val = 17.6 * sqrt(beta_val * Y_val - 1.1) - 5 * log10(beta_val * Y_val - 1.1) - 8;
        else
            GY_val = 20 * log10(beta_val * Y_val + 0.1 * (beta_val * Y_val)^3);
        end
    end
end