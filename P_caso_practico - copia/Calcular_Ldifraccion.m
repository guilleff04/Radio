function Ldif = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K)
% Calcular_Ldifraccion: Calcula las pérdidas por difracción (en dB) de un radioenlace.
%
% Entradas:
%   d1     - Vector con las distancias desde la estación 1 a cada obstáculo (m)
%   ee_et1 - Elevación del terreno en la base de la antena 1 (m)
%   ee_et2 - Elevación del terreno en la base de la antena 2 (m)
%   ee     - Vector con las elevaciones del terreno de cada obstáculo (m)
%   d      - Distancia total entre las estaciones 1 y 2 (m)
%   f      - Frecuencia de operación (Hz)
%   het1   - Altura de la antena 1 sobre el terreno (m)
%   het2   - Altura de la antena 2 sobre el terreno (m)
%   K      - Factor de radio terrestre equivalente (adimensional, ej: 4/3)
%
% Salida:
%   Ldif   - Pérdidas totales por difracción (dB)

    % 1. Parámetros básicos y cálculos generales
    d2 = d - d1;                              % Distancia desde cada obstáculo a la estación 2 (m)
    velocidad_luz = 3e8;                      % Velocidad de la luz (m/s)
    lambda = velocidad_luz / f;               % Longitud de onda (m)
    RT = earthRadius('meters');               % Radio real de la Tierra (m)
    
    R1 = sqrt(lambda .* (d1 .* d2) ./ d);     % Radio de la primera zona de Fresnel (m)
    m_et1_et2 = (het2 + ee_et2 - het1 - ee_et1) / d; % Pendiente del rayo directo (adimensional)
    y = m_et1_et2 .* d1 + het1 + ee_et1;      % Altura del rayo directo en cada obstáculo (m)
    b = (d1 .* d2) ./ (2 .* K .* RT);         % Flecha por curvatura terrestre (m)
    c = (b + ee) - y;                         % Despejamiento / obstrucción respecto al rayo (m)
    v = sqrt(2) .* c ./ R1;                   % Parámetro de Fresnel-Kirchhoff (adimensional)
    
    % 2. Clasificación del caso de difracción y cálculo de Ldif
    picos_conflictivos = v > -0.78;           % Identifica obstáculos que invaden la zona crítica
    num_picos = sum(picos_conflictivos);      % Cuenta cuántos obstáculos afectan a la señal
    
    if num_picos == 0
        % Caso 0: Trayecto despejado (ningún obstáculo supera el umbral v = -0.78)
        Ldif = 0; 
        
    elseif num_picos == 1
        % Caso 1: Obstáculo agudo aislado (fórmula de arista de cuchillo)
        v_eval = max(v(picos_conflictivos));
        Ldif = 6.9 + 20 * log10(sqrt((v_eval - 0.1)^2 + 1) + v_eval - 0.1);
        
    else
        % Caso 2: Múltiples obstáculos -> Se aplica el Método de Bullington
        % Calcula la pendiente máxima desde el transmisor (et1) y desde el receptor (et2)
        m_et1mx = max((ee + b - het1 - ee_et1) ./ d1);
        m_et2mx = max((ee + b - het2 - ee_et2) ./ d2);
        
        if m_et1mx <= m_et1_et2
            % Subcaso A: Todos los picos quedan por debajo del rayo directo;
            % se toma directamente el parámetro v del obstáculo más crítico
            v_eval = max(v);
        else
            % Subcaso B: Al menos un pico obstruye el rayo directo;
            % se construye un obstáculo ficticio en la intersección de las pendientes máximas
            d1_fic = (m_et2mx * d + ee_et2 + het2 - ee_et1 - het1) / (m_et1mx + m_et2mx); 
            d2_fic = d - d1_fic;
            ee_fic = m_et1mx * d1_fic + ee_et1 + het1; 
            y_fic  = m_et1_et2 * d1_fic + het1 + ee_et1; 
            c_fic  = ee_fic - y_fic; 
            R1_fic = sqrt(lambda * (d1_fic * d2_fic) / d);
            
            v_eval = sqrt(2) * c_fic / R1_fic;
        end
        
        % Pérdidas por arista de cuchillo (L_cu) y corrección empírica de Bullington (UIT-R)
        L_cu = 6.9 + 20 * log10(sqrt((v_eval - 0.1)^2 + 1) + v_eval - 0.1); 
        Ldif = L_cu + (1 - exp(-L_cu / 6)) * (10 + 0.02 * (d / 1000));
    end
end