function [Prx, PIRE, Lbf, Lb] = Calcular_Prx_Ptx(Ptx, Lt_tx, Gtx, d, f, Lad, Grx, Lt_rx)
    % Parámetros de entrada:
    % Ptx: Potencia disponible a la salida del transmisor (dBW o dBm)
    % Lt_tx: Pérdidas del terminal transmisor (dB)
    % Gtx: Ganancia máxima de la antena transmisora (dBi)
    % d: Distancia total del enlace (m)
    % f: Frecuencia de operación (Hz)
    % Lad: Pérdidas adicionales (difracción, gases, lluvia, etc.) en dB
    % Grx: Ganancia máxima de la antena receptora (dBi)
    % Lt_rx: Pérdidas del terminal receptor (dB)

    % Velocidad de la luz y longitud de onda
    c = 3e8; % m/s
    lambda = c / f; % m

    % 1. Cálculo de la PIRE (Potencia Isotrópica Radiada Equivalente)
    PIRE = Ptx - Lt_tx + Gtx; 
    
    % 2. Cálculo de las pérdidas en el espacio libre (Lbf)
    Lbf = 20 * log10((4 * pi * d) / lambda);
    
    % 3. Cálculo de las pérdidas básicas totales (Lb)
    Lb = Lbf + Lad;%dB
    
    % 4. Cálculo de la Potencia Recibida (Prx)
    Prx = PIRE - Lb + Grx - Lt_rx;
end