%Este ejercicio es de difraccion con obstaculos para varias k
clc;clear all;

K_vector = [4/3, 0.75 1 4/3];
num_K = length(K_vector);

f=1.8e9;

d=15.59e3;Gant=14;Lt=1;
ee_et1=783.5;het1=15;ee_et2=782.6;het2=23;
ee=[785.177; 799.376; 787.175]; d1=[8.9093e3; 9.86931e3; 10.6493e3];

disp('==================================================');
disp('   3.2 VARIACIÓN DE PÉRDIDAS POR DIFRACCIÓN (K)   ');
disp('==================================================');

% Vectores para almacenar los resultados y graficar
Lcu_resultados = zeros(1, num_K);
Ltotales_resultados = zeros(1, num_K);

% Bucle iterativo sobre los valores de K
for i = 1:num_K
    K_actual = K_vector(i);
    
    % Cálculos geométricos básicos para mostrar en la tabla
    RT = 6371000;
    d2 = d - d1;
    b = (d1 .* d2) ./ (2 .* K_actual .* RT);
    
    m_et1_et2 = (het2 + ee_et2 - het1 - ee_et1) / d;
    m_et1mx = max((ee + b - het1 - ee_et1) ./ d1);
    m_et2mx = max((ee + b - het2 - ee_et2) ./ d2);

    % Llamada a la función modificada de Bullington
    [L_cu, L_total] = Calcular_Bullington(d1, ee_et1, ee_et2, ee, d, f, het1, het2, K_actual);
    
    % Almacenamos resultados
    Lcu_resultados(i) = L_cu;
    Ltotales_resultados(i) = L_total;
    % Impresión de resultados para rellenar la tabla del Excel
    disp(['--- Resultados para K = ', num2str(K_actual, 3), ' ---']);
    disp(['Pendiente del rayo (m_et1_et2)       : ', num2str(m_et1_et2)]);
    disp(['Pte. máx. del Tx a un obstáculo      : ', num2str(m_et1mx)]);
    disp(['Pte. máx. del Rx a un obstáculo      : ', num2str(m_et2mx)]);
    disp(['Pérdidas en filo de cuchillo (dB)    : ', num2str(L_cu)]);
    disp(['Pérdidas de difracción totales (dB)  : ', num2str(L_total)]);
    disp(' ');
end


