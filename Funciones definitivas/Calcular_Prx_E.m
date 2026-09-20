%Esta funcion calcula la Prx a partir del campo E(dBu)
function [Prx, PIRE, Flujo, Sef] = Calcular_Prx_E(E_dBu, f, d, Grx, Lt, Lad)
    % Parámetros de entrada:
    % E_dBu: Campo eléctrico recibido (dBµV/m)
    % f: Frecuencia de operación (Hz)
    % d: Distancia total del enlace (m)
    % Grx: Ganancia máxima de la antena receptora (dBi)
    % Lt: Pérdidas del terminal receptor (dB)
    % Lad: Pérdidas adicionales en el trayecto (difracción, gases, etc.) en dB

    % Velocidad de la luz y longitud de onda
    c = 3e8; % m/s
    lambda = c / f; % m

    % 1. Cálculo del flujo o densidad de potencia (Phi)
    % La fórmula teórica es Phi = e^2 / (120*pi)
    % Pasando de dBµV/m a dBW/m^2:
    Flujo = E_dBu - 120 - 10 * log10(120 * pi);

    % 2. Cálculo de la superficie eficaz (Sef)
    % La fórmula es Sef = (lambda^2 / 4*pi) * g_max,rx
    Sef_iso = 10 * log10((lambda^2) / (4 * pi)); % Área efectiva isotrópica en dB(m^2)
    Sef = Sef_iso + Grx; % Añadimos la ganancia de la antena en dBi

    % 3. Cálculo de la Potencia Recibida (Prx)
    % Si E_dBu es el campo en el ESPACIO LIBRE, debemos restar las Lad aquí.
    % Prx = Flujo * Sef / lt
    Prx = Flujo + Sef - Lt - Lad; % Todo en dBW

    % 4. Cálculo de la PIRE (Potencia Isotrópica Radiada Equivalente)
    % En espacio libre: Phi = PIRE / (4*pi*d^2) -> PIRE = Phi * 4*pi*d^2
    % Si el Flujo calculado ya incluyera Lad, habría que sumarlo. 
    % Asumiendo que E_dBu es el campo en espacio libre:
    PIRE = Flujo + 10 * log10(4 * pi * d^2); % Resultado en dBW
end