function Ldif = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K)
    % Parámetros de entrada:
    % d1: Vector con las distancias desde el transmisor 1 al obstáculo i (m)
    % ee_et1, ee_et2: Elevaciones del terreno en las bases de las antenas (m)
    % ee: Vector con las elevaciones del terreno de cada obstáculo (m)
    % d: Distancia total entre antenas (m)
    % f: Frecuencia de operación (Hz)
    % het1, het2: Alturas de las antenas (m)
    % K: Factor de radio terrestre equivalente
    
    % 1. Parámetros básicos y cálculos generales
    d2 = d - d1; 
    velocidad_luz = 3e8; 
    lambda = velocidad_luz / f; 
    RT = 6371000; 
    
    R1 = sqrt(lambda .* (d1 .* d2) ./ d); 
    m_et1_et2 = (het2 + ee_et2 - het1 - ee_et1) / d; 
    y = m_et1_et2 .* d1 + het1 + ee_et1; 
    b = (d1 .* d2) ./ (2 .* K .* RT); 
    c = (b + ee) - y; 
    v = sqrt(2) .* c ./ R1; 
    
    % 2. Clasificación del caso de difracción
    picos_conflictivos = v > -0.78;
    num_picos = sum(picos_conflictivos);
    
    if num_picos == 0
        tipo_caso = "Caso sin picos (Difracción nula)";
        Ldif = 0; 
        v_eval = max(v); % Solo para mostrar 
        
    elseif num_picos == 1
        tipo_caso = "Caso con 1 pico (Obstáculo agudo aislado)";
        v_eval = max(v(picos_conflictivos));
        Ldif = 6.9 + 20 * log10(sqrt((v_eval - 0.1)^2 + 1) + v_eval - 0.1); 
        
    else
        % Método de Bullington
        m_et1mx = max((ee + b - het1 - ee_et1) ./ d1); %Evaluación de la pendiente máxima en el lado del transmisor
        m_et2mx = max((ee + b - het2 - ee_et2) ./ d2); %Evaluación de la pendiente máxima en el lado del receptor
        
        if m_et1mx <= m_et1_et2
            tipo_caso = "Bullington: Múltiples picos por DEBAJO del rayo directo (Pico maximo)";
            v_eval = max(v);
        else
            tipo_caso = "Bullington: Múltiples picos con al menos un pico por ENCIMA del rayo directo (Pico ficticio)";
            
            d1_fic = (m_et2mx * d + ee_et2 + het2 - ee_et1 - het1) / (m_et1mx + m_et2mx); 
            d2_fic = d - d1_fic;
            ee_fic = m_et1mx * d1_fic + ee_et1 + het1; 
            
            y_fic = m_et1_et2 * d1_fic + het1 + ee_et1; 
            c_fic = ee_fic - y_fic; 
            R1_fic = sqrt(lambda * (d1_fic * d2_fic) / d);
            v_fic = sqrt(2) * c_fic / R1_fic;
            
            v_eval = v_fic;
        end
        
        L_cu = 6.9 + 20 * log10(sqrt((v_eval - 0.1)^2 + 1) + v_eval - 0.1); 
        Ldif= L_cu + (1 - exp(-L_cu / 6)) * (10 + 0.02 * (d / 1000));

    end
    
    % 3. Impresión de resultados por consola
    disp('==================================================');
    disp('           CÁLCULOS DE DIFRACCIÓN                 ');
    disp('==================================================');
    disp(['Pendiente rayo directo (m_et1_et2) : ', num2str(m_et1_et2)]);
    disp(['Escenario detectado                : ', char(tipo_caso)]);
    disp(' ');
    
    disp('--- Variables Intermedias (Vectores) ---');
    % Creación de la tabla asegurando que los vectores sean columnas usando (:)
    Tabla_Intermedias = table(d1(:), ee(:), R1(:), y(:), b(:), c(:), v(:), ...
        'VariableNames', {'d1_m', 'ee_m', 'R1_m', 'y_m', 'b_m', 'c_m', 'v'});
    disp(Tabla_Intermedias);
    disp(' ');
    
    if num_picos > 1
        disp('--- Resultados de Bullington ---');
        disp(['Pendiente máx Tx (m_et1mx) : ', num2str(m_et1mx)]);
        disp(['Pendiente máx Rx (m_et2mx) : ', num2str(m_et2mx)]);
        
        if m_et1mx > m_et1_et2
            disp('--- Coordenadas del Pico Ficticio ---');
            disp(['Distancia d1_fic (m)   : ', num2str(d1_fic)]);
            disp(['Distancia d2_fic (m)   : ', num2str(d2_fic)]);
            disp(['Elevación ee_fic (m)   : ', num2str(ee_fic)]);
            disp(['Altura rayo y_fic (m)  : ', num2str(y_fic)]);
            disp(['Despejamiento c_fic (m): ', num2str(c_fic)]);
            disp(['Radio Fresnel R1_fic(m): ', num2str(R1_fic)]);
            disp(['Parámetro v_fic        : ', num2str(v_fic)]);
        end
        disp(' ');
    end
    
    disp(['>> Valor final v evaluado         = ', num2str(v_eval)]);
    disp(['>> Pérdidas por arista de cuchillo (Lcu) = ', num2str(L_cu), ' dB']);
    disp(['>> PÉRDIDAS POR DIFRACCIÓN (Ldif) = ', num2str(Ldif), ' dB']);
    disp('==================================================');
end