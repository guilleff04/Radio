% ATPC como mecanismo de proteccion, sacar Teq a partir de TH
clear ;clc;
%Datos: No hay perdidas ni por difraccion ni por reflexion

f = 28.5e9; % Hz
d = 21e3;   % Distancia (m)
lat=47.487542;lon=19.003292;

Ptx_CMD = 31.2;       % Potencia máxima del ATPC en CMD (dBm)
Ptx_CN=3.5;            %Potencia mínima del ATPC en CN (dBm)  
Gmax = 42.8;          % dBm
atenuacion_4deg = 22; % Atenuación de la antena 2 (desviada 4º)
G2 = Gmax - atenuacion_4deg;


Lt = 1;               % dB
lt=10^(Lt/10);
G_LNA = 15;
g_LNA = 10^(G_LNA / 10);
F_LNA = 5;
f_LNA = 10^(F_LNA / 10);
L_mezclador = 8;
l_mezclador=10^(L_mezclador / 10);
G_amp=18;
g_amp=10^(G_amp/10);

Rb = 40e6;            % Régimen binario (bps)
M = 16;               % 16QAM
Bn=Rb/log2(16);       %Ancho de banda del filtro (Hz)
CNR_ideal = 11;       % CNR ideal (dB)
degradacion = 1.5;    % Degradación del filtro (dB)
CNR_real=CNR_ideal+degradacion;

% 1) Figura de ruido máxima del amplificador

[Lbf, Latm] = Calcular_Lb_std(d, f);
Lb=Lbf+Latm;

MD=Ptx_CMD-Ptx_CN; %dB
PrxCN = Ptx_CMD - Lt + Gmax - Lb - MD + G2 - Lt; %dBm
TH = PrxCN-30; % Umbral de sensibilidad dBW

To=290; %K
K_ruido=1.38e-23;
N=TH-CNR_real; %Ruido en B: N_B=10*log10(K*Teq*Bn)
Teq=10^(N/10)/(K_ruido*Bn);
Tt=To*(lt-1);
TLNA=To*(f_LNA-1);
Tmez=To*(l_mezclador-1);
Tamp = (Teq - To/lt - Tt/lt - TLNA - Tmez/g_LNA) * (g_LNA / l_mezclador);
f_amp = 1+(Tamp / To);
F_amp=10*log10(f_amp); %dB

% Tamp=To*(f_amp-1);
% Teq=To/lt+Tt/lt+TLNA+Tmez/g_LNA+Tamp*l_mezclador/g_LNA; %K

% 2) MTTR máximo
MTBF = 880000; % (horas)
U_total = 0.07; % Indisponibilidad total deseada

[Rp,~,~,~,~] = itur_p0837_7_annex1(0.01,lat,lon,0);
K=0.2137; alpha=0.9629;
q = q_terrenal(f, d, Rp, K, alpha, MD);
Ueq=U_total-q;
%U_eq =  2*(MTTR * 100) / (MTBF + MTTR);
MTTR = (Ueq * MTBF) / (200 - Ueq);