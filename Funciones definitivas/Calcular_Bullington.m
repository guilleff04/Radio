function [L_cu, Ldif] = Calcular_Bullington(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K)
    % Cálculos generales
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

    % Evaluamos conflictos
    picos_conflictivos = v > -0.78;
    num_picos = sum(picos_conflictivos);

    % disp('==================================================');
    % disp('           TESTEO DEL CÁLCULO (BULLINGTON)        ');
    % disp('==================================================');

    if num_picos == 0
        Ldif = 0;
        disp('Caso sin picos: No hay atenuación por difracción.');
    else
        % Método de Bullington Universal
        pendientes_tx = (ee + b - het1 - ee_et1) ./ d1;
        m_et1mx = max(pendientes_tx);
        m_et2mx = max((ee + b - het2 - ee_et2) ./ d2);

        if m_et1mx <= m_et1_et2
            % PASO 3.a: Máxima pendiente Tx menor que el rayo[cite: 9]
            v_eval = max(v);
            
            % 1. Pérdidas por arista de cuchillo (Lcu)[cite: 7, 9]
            L_cu = 6.9 + 20 * log10(sqrt((v_eval - 0.1)^2 + 1) + v_eval - 0.1); 
            
            % 2. Pérdidas totales con corrección por obstáculo redondeado[cite: 7, 9]
            Ldif = L_cu + (1 - exp(-L_cu / 6)) * (10 + 0.02 * (d / 1000));
            
            idx_max = find(v == v_eval, 1); % Localizamos qué obstáculo es el dominante

             disp('>> ESCENARIO: PASO 3.a (Máxima pendiente Tx <= pendiente rayo)');
             disp('--------------------------------------------------');
             disp(['Pendiente del transmisor al obstáculo : ', num2str(m_et1mx)]);
             disp(['Pendiente del rayo directo            : ', num2str(m_et1_et2)]);
             disp(' ');
             disp('--- Datos del obstáculo dominante ---');
             disp(['Flecha del obstáculo (b)              : ', num2str(b(idx_max)), ' m']);
             disp(['Altura del rayo en el obstáculo (y)   : ', num2str(y(idx_max)), ' m']);
             disp(['Despejamiento del obstáculo (c)       : ', num2str(c(idx_max)), ' m']);
             disp(['1er radio de Fresnel (R1)             : ', num2str(R1(idx_max)), ' m']);
             disp(['Parámetro de difracción del obstáculo : ', num2str(v(idx_max))]);
             disp(' ');
             disp(['Pérdidas de difracción debidas al obstáculo de máx pte (Lcu): ', num2str(L_cu), ' dB']);
            
        else
            % PASO 3.b: Máxima pendiente Tx mayor que el rayo[cite: 9]
            d1_fic = (m_et2mx * d + ee_et2 + het2 - ee_et1 - het1) / (m_et1mx + m_et2mx);
            d2_fic = d - d1_fic;
            ee_fic = m_et1mx * d1_fic + ee_et1 + het1;
            
            y_fic = m_et1_et2 * d1_fic + het1 + ee_et1;
            c_fic = ee_fic - y_fic;
            R1_fic = sqrt(lambda * (d1_fic * d2_fic) / d);
            v_fic = sqrt(2) * c_fic / R1_fic;
            
            v_eval = v_fic;
            
            % 1. Pérdidas por arista de cuchillo (Lcu)[cite: 7, 9]
            L_cu = 6.9 + 20 * log10(sqrt((v_eval - 0.1)^2 + 1) + v_eval - 0.1);
            
            % 2. Pérdidas totales con corrección por obstáculo redondeado[cite: 7, 9]
            Ldif = L_cu + (1 - exp(-L_cu / 6)) * (10 + 0.02 * (d / 1000));

             disp('>> ESCENARIO: PASO 3.b (Máxima pendiente Tx > pendiente rayo)');
             disp('--------------------------------------------------');
             disp(['Pendiente máxima del Tx a un obstáculo: ', num2str(m_et1mx)]);
             disp(['Pendiente máxima del Rx a un obstáculo: ', num2str(m_et2mx)]);
             disp(' ');
             disp('--- Datos del obstáculo ficticio ---');
             disp(['Distancia del Tx al obs ficticio      : ', num2str(d1_fic / 1000), ' km']);
             disp(['Distancia del Rx al obs ficticio      : ', num2str(d2_fic / 1000), ' km']);
             disp(['Elevación del obstáculo ficticio      : ', num2str(ee_fic), ' m']);
             disp(['Altura del rayo en el obs ficticio    : ', num2str(y_fic), ' m']);
             disp(['Despejamiento del obstáculo ficticio  : ', num2str(c_fic), ' m']);
             disp(['1er radio Fresnel obs ficticio (R1)   : ', num2str(R1_fic), ' m']);
             disp(['Parámetro difracción obs ficticio     : ', num2str(v_fic)]);
             disp(' ');
             disp(['Pérdidas de difracción debidas al obstáculo ficticio (Lcu)  : ', num2str(L_cu), ' dB']); 
        end
    end
    
     disp('--------------------------------------------------');
     disp(['Pérdidas de difracción totales                        : ', num2str(Ldif), ' dB']);
     disp('==================================================');
end