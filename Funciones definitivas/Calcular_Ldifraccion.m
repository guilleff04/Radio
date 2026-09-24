%Esta funcion calcula la pérdida por difracción en un enlace de radiofrecuencia considerando múltiples obstáculos.
function [Ldif, tipo_caso, c, v, R1, pico_ficticio, pendiente] = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K)
    % Parámetros de entrada:
    % d1: Vector con las distancias desde el transmisor 1 al obstáculo i (m)
    % ee_et1, ee_et2: Elevaciones del terreno en las bases de las antenas (m)
    % ee: Vector con las elevaciones del terreno de cada obstáculo (m)
    % d: Distancia total entre antenas (m)
    % f: Frecuencia de operación (Hz)
    % het1, het2: Alturas de las antenas (m)
    % K: Factor de radio terrestre equivalente


    % Cálculo de parámetros 
    d2 = d - d1; % La distancia d2 se deduce de la total
    velocidad_luz = 3e8; % m/s
    lambda = velocidad_luz / f; % Longitud de onda (m)
    RT= 6371000; % Radio de la Tierra (m)
    % Inicialización de estructuras de salida
    pico_ficticio = struct('d1_fic', NaN, 'd2_fic', NaN, 'ee_fic', NaN, 'c_fic', NaN, 'v_fic', NaN);
    pendiente = struct('m_et1_et2', NaN, 'm_et1mx', NaN, 'm_et2mx', NaN);
    
    % 1. Cálculos intermedios para cada pico
    % Radio de la primera zona de Fresnel
    R1 = sqrt(lambda .* (d1 .* d2) ./ d); % d es equivalente a d1 + d2
    
    % Pendiente del rayo directo 
    m_et1_et2 = (het2 + ee_et2 - het1 - ee_et1) / d; 
    pendiente.m_et1_et2 = m_et1_et2;
    
    % Altura del rayo óptico respecto al nivel del mar
    y = m_et1_et2 .* d1 + het1 + ee_et1; 
    
    % Flecha asociada al radio ficticio de la Tierra
    b = (d1 .* d2) ./ (2 .* K .* RT); 
    
    % Despejamiento entre el rayo óptico y el terreno
    c = (b + ee) - y; 
    
    % Parámetro de difracción para cada obstáculo
    v = sqrt(2) .* c ./ R1; 
    
    % 2. Clasificación del caso de difracción
    picos_conflictivos = v > -0.78;
    num_picos = sum(picos_conflictivos); %Cuenta el número de picos conflictivos
    
    if num_picos == 0
        tipo_caso = "Caso sin picos";
        Ldif = 0; % Para todos los obstáculos v <= -0.78
        
    elseif num_picos == 1
        tipo_caso = "Caso con un pico";
        v_max = max(v(picos_conflictivos));
        % Fórmula para obstáculo agudo aislado
        Ldif = 6.9 + 20 * log10(sqrt((v_max - 0.1)^2 + 1) + v_max - 0.1); 
        
    else
        tipo_caso = "Caso con i picos";
        
        % Método de Bullington para múltiples obstáculos
        % Paso 1: Peores pendientes desde ET1 y ET2
        m_et1mx = max((ee + b - het1 - ee_et1) ./ d1); 
        m_et2mx = max((ee + b - het2 - ee_et2) ./ d2); 
        disp("m_et2mx = " + m_et2mx + " [m]");
        % Guardamos las pendientes máximas en la salida
        pendiente.m_et1mx = m_et1mx;
        pendiente.m_et2mx = m_et2mx;
        
        % Paso 2: Cálculo del pico ficticio
        d1_fic = (m_et2mx * d + ee_et2 + het2 - ee_et1 - het1) / (m_et1mx + m_et2mx); 
        d2_fic = d - d1_fic;
        ee_fic = m_et1mx * d1_fic + ee_et1 + het1; 
        
        % Altura del rayo óptico en el pico ficticio
        y_fic = m_et1_et2 * d1_fic + het1 + ee_et1; 
        c_fic = ee_fic - y_fic; 
        
        R1_fic = sqrt(lambda * (d1_fic * d2_fic) / d);
        v_fic = sqrt(2) * c_fic / R1_fic;
        
        % Guardar valores del pico ficticio en la estructura de salida
        pico_ficticio.d1_fic = d1_fic;
        pico_ficticio.d2_fic = d2_fic;
        pico_ficticio.ee_fic = ee_fic;
        pico_ficticio.c_fic = c_fic;
        pico_ficticio.v_fic = v_fic;
        
        % Evaluación de la pérdida por difracción
        if m_et1mx <= m_et1_et2
            v_eval = max(v);
        else
            v_eval = v_fic;
        end
        
        Ldif = 6.9 + 20 * log10(sqrt((v_eval - 0.1)^2 + 1) + v_eval - 0.1); 
    end
end