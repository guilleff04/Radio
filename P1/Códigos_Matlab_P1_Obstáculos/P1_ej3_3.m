% 1. Definición de parámetros (Solo > 800 MHz)
f_vec = [1800, 2800, 3800, 4800, 7500, 12600, 17800, 23000] * 1e6;
K = 4/3; 

% Matrices para f > 800 MHz (3 obstáculos x 8 frecuencias)
do1_rest = [8.9e3, 9e3, 9.119e3, 9.209e3, 9.369e3, 9.439e3, 9.479e3, 9.499e3; ...
            9.86e3, 9.86e3, 9.86e3, 9.86e3, 9.86e3, 9.86e3, 9.86e3, 9.86e3; ...
            10.64e3, 10.469e3, 10.419e3, 10.359e3, 10.259e3, 10.169e3, 10.109e3, 10.089e3];
            
eeo_rest = [785.177, 787.899, 789.649, 790.753, 792.578, 794.259, 795.166, 795.619; ...
            799.376, 799.376, 799.376, 799.376, 799.376, 799.376, 799.376, 799.376; ...
            787.175, 790.151, 790.983, 791.958, 793.462, 794.184, 795.722, 796.028];

N = length(f_vec);

% Preasignación de vectores de resultados
Lcuch_a_vec = zeros(N, 1); Lad_a_vec = zeros(N, 1);
Lcuch_b_vec = zeros(N, 1); Lad_b_vec = zeros(N, 1);

% 2. Bucle de cálculo
for i = 1:N
    f_actual = f_vec(i);
    d1_actual = do1_rest(:, i);
    ee_actual = eeo_rest(:, i);
    
    % --- Caso a) Cota original ---
    [Lcuch_a, Lad_a] = Calcular_Bullington(d1_actual, ee_et1, ee_et2, ee_actual, d, f_actual, het1, het2, K);
    Lcuch_a_vec(i) = Lcuch_a;
    Lad_a_vec(i) = Lad_a;
    
    % --- Caso b) Cota dominante a 811 m ---
    ee_b = ee_actual;
    [~, idx_max] = max(ee_b); 
    ee_b(idx_max) = 811;      
    
    [Lcuch_b, Lad_b] = Calcular_Bullington(d1_actual, ee_et1, ee_et2, ee_b, d, f_actual, het1, het2, K);
    Lcuch_b_vec(i) = Lcuch_b;
    Lad_b_vec(i) = Lad_b;
end

% 3. Mostrar tablas por pantalla
Frecuencia_MHz = (f_vec / 1e6)';

Tabla_A = table(Frecuencia_MHz, Lcuch_a_vec, Lad_a_vec, ...
    'VariableNames', {'Frecuencia_MHz', 'Lcuch_dB', 'Lad_dB'});

Tabla_B = table(Frecuencia_MHz, Lcuch_b_vec, Lad_b_vec, ...
    'VariableNames', {'Frecuencia_MHz', 'Lcuch_dB', 'Lad_dB'});

disp('================================================================');
disp('   CASO A: FRECUENCIAS > 800 MHz CON COTA ORIGINAL (~799m)      ');
disp('================================================================');
disp(Tabla_A);

disp(' ');
disp('================================================================');
disp('   CASO B: FRECUENCIAS > 800 MHz CON COTA DOMINANTE A 811m      ');
disp('================================================================');
disp(Tabla_B);