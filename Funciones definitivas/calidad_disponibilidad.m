function [U_total, U_equipos] = calidad_disponibilidad(MTTR, MTBF, q)
% CALIDAD_DISPONIBILIDAD Calcula la indisponibilidad y disponibilidad total
% de un radioenlace, considerando fallos de equipos y lluvia.
%
% ENTRADAS:
%   MTTR     : Vector o escalar con el Mean Time To Repair de cada equipo (en horas).
%   MTBF     : Vector o escalar con el Mean Time Between Failures de cada equipo (en horas).
%              Nota: MTTR y MTBF deben tener la misma longitud (N equipos).
%   q        : Porcentaje de indisponibilidad por lluvia (%).
%
% SALIDAS:
%   U_total    : Indisponibilidad total del radioenlace (%).
%   U_equipos  : Indisponibilidad debida únicamente a los equipos (%).

    % 1. Comprobación de seguridad para las dimensiones
    if length(MTTR) ~= length(MTBF)
        error('Error: Los vectores MTTR y MTBF deben tener la misma cantidad de elementos.');
    end

    % 2. Cálculo de la indisponibilidad individual y por equipos
    % Fórmula: U_eq = (MTTR * 100) / (MTBF + MTTR) para cada equipo
    U_eq =  (MTTR .* 100) ./ (MTBF + MTTR); 
    
    % Sumamos las indisponibilidades de los N equipos
    U_equipos = sum(U_eq); 

    % 3. Cálculo de la indisponibilidad total
    % Fórmula: U_total(%) = U_equipos(%) + q(%)
    U_total = U_equipos + q; 

    
    % (Opcional) Imprimir por consola los resultados si se desea:
    fprintf('--- RESULTADOS DE DISPONIBILIDAD ---\n');
    fprintf('Indisponibilidad por equipos: %.6f %%\n', U_equipos);
    fprintf('Indisponibilidad por lluvia : %.6f %%\n', q);
    fprintf('Indisponibilidad TOTAL (U)  : %.6f %%\n', U_total);
    fprintf('------------------------------------\n');

end