%Determinar indisponibilidad a partir de Eb/En0
clear ; clc;

%Datos del problema: No hay ni pérdidas por difracción ni por reflexión
% --- Variables del entorno y sistema ---
f = 23e9;         % Frecuencia (Hz)
d = 30e3;          % Distancia (m)
Lat = 13.041643;     % Latitud
Lon = 77.039904;     % Longitud

% --- Ganancias y equipos ---
Gant = 46.3;         % dB
g_ant=10^(Gant/10);
Lt = 1;              % dB
lt=10^(Lt/10);
G_LNA = 20;          % dB
g_LNA=10^(G_LNA/10);
F_LNA = 4;           % dB
f_LNA=10^(F_LNA/10);
G_mezclador = 10;    % dB
g_mezclador=10^(G_mezclador/10);
F_mezclador = 10;    % dB
f_mezclador=10^(F_mezclador/10);
L_CAG = 25;          % Atenuador máximo (Margen de Desvanecimiento) 
l_cag=10^(L_CAG/10);

MD=L_CAG;            %Margen de Desvanecimiento 
PIRE = 66;           % dBm
MTTR = 84;           % h
MTBF = 255e3;        % h
U_eq =  2*(MTTR * 100) / (MTBF + MTTR);

% --- Modulación ---
Rb = 271.25e6;       % bps
M = 128;             % 128QAM
Rb_info = Rb * (4/7);% Aplicación del código FEC, Rinfo<Rb
Bn = (Rb / log2(M)) ;

% 1) Degradación debida al filtro
% Llamada a tu función para pérdidas espaciales
[Lbf, Latm] = Calcular_Lb_std(d, f);

% Balance de potencia y umbral
Prx_CN = PIRE - Lbf -Latm + Gant - Lt; %dBm
TH = Prx_CN - MD; %dBm

To=290;K_ruido=1.38e-23;
Tt=To*(lt-1);
TLNA=To*(f_LNA-1);
Tmez=To*(f_mezclador-1);
Tcag=To*(l_cag-1);
Teq=To/lt + Tt/lt + TLNA + Tmez/g_LNA + Tcag/g_LNA/g_mezclador;

no=K_ruido*Teq; %W
No=10*log10(no)+30; %dBm

% Eb/N0 real
EbN0_real = TH - 10*log10(Rb_info) - No;

%Eb/No ideal,Lectura ideal en gráfica
EbN0_ideal = 17.5;   % Aproximado para BER 10^-3
degradacion = EbN0_real - EbN0_ideal;


% 2) Indisponibilidad del radioenlace
% a) Obtener intensidad de lluvia al 0.01% usando tu función ITU
[R001, ~, ~, ~, ~] = itur_p0837_7_annex1(0.01, Lat, Lon, 0);

% Parámetros k y alpha (Polarización Horizontal a 23 GHz)
k_H = 0.1286; 
alpha_H = 1.0214;

% c) Obtener la indisponibilidad por lluvia (q) usando la función analítica
% Se pasa el L_CAG (25 dB) como el desvanecimiento límite (Fq)
q = q_terrenal(f, d, R001, k_H, alpha_H, MD);

% d) Calcular la indisponibilidad total sumando equipos y lluvia
U_total=q+U_eq;
