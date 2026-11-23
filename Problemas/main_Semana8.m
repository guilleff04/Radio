%Indisponibilidad con vanos, atenuador variable como mecanismo de proteccion
clear ;clc;

%Datos del problema:No hay pérdidas ni por reflexión ni difracción
f=52e9;%frecuencia en Hz
Gant=45;%ganancia de la antena en dB
PIRE=60;%dBW
alpha=0.7783;
K=0.6901;
dt=35e3;%distancia total entre las estaciones terminales en metros
d_secciones=[23e3 12e3];%distancia de cada sección en metros
d_vanos=[15e3 8e3 12e3];%distancia vanos

Lt=1.1;%Pérdidas en los terminales en dB
lt=10^(Lt/10);
F_receptor=6;
f_receptor=10^(F_receptor/10);

MTTR=40;MTBF=2*10^6;%tiempo medio de reparación y tiempo medio entre fallos en horas
N_eq=[1.5 1.5 2]; %Nº equipos en cada vano
Rp=38; %mm/h , promedio de lluvia para q=0.01%

degradacion=1.5;
Rb_info=15e6;

%Determina la calidad de disponibilidad para una BER máxima de 10^-4 (Eb/No=15dB)
To=290;K_ruido=1.38e-23;
Eb_No_Real=15+degradacion;%dB

T_t=To*(lt-1);
T_rx=To*(f_receptor-1);
T_eq=(To/lt)+(T_t/lt)+(T_rx);%Temperatura equivalente del sistema

no=K_ruido*T_eq;% W/Hz
No=10*log10(no)+30;%dB[mW/Hz]
TH=Eb_No_Real+10*log10(Rb_info)+No;%dBm, es lo mismo para los 3

% Cálculo por vanos
n_vanos = length(d_vanos);

% Prealocación de vectores
Lbf    = zeros(1, n_vanos);
Latm   = zeros(1, n_vanos);
Lb     = zeros(1, n_vanos);
Prx_CN = zeros(1, n_vanos);
Fq     = zeros(1, n_vanos);
q      = zeros(1, n_vanos);

for i = 1:n_vanos
    [Lbf(i), Latm(i)] = Calcular_Lb_std(d_vanos(i), f);
    Lb(i)     = Lbf(i) + Latm(i);
    Prx_CN(i) = PIRE + 30 + Gant - Lt - Lb(i); % Potencia recibida en dBm
    Fq(i)     = Prx_CN(i) - TH;                % Margen dinámico (MD = Fq) en dB
    
    if Fq(i) > 0
        q(i) = q_terrenal(f, d_vanos(i), Rp, K, alpha, Fq(i)); % Indisponibilidad por lluvia (%)
    else
        q(i) = 100; % Sin margen en condiciones normales
        warning('El vano %d no cumple el umbral en condiciones normales (Fq <= 0).', i);
    end
end

% Cálculo vectorizado de indisponibilidad por equipos (fuera del bucle)
Ueq = N_eq * (MTTR * 100) / (MTBF + MTTR); % (%)

% Indisponibilidad total del radioenlace
U_lluvia_total = sum(q);
U_eq_total     = sum(Ueq);
Utotal         = U_eq_total + U_lluvia_total;

%Resumen de resultados
Vano = (1:n_vanos)';
Resumen = table(Vano, d_vanos'/1e3, Lb', Prx_CN', Fq', q', Ueq', ...
    'VariableNames', {'Vano', 'd_km', 'Lb_dB', 'Prx_CN_dBm', 'MD_dB', 'U_lluvia_pct', 'U_eq_pct'});

disp(Resumen);
fprintf('Indisponibilidad total por lluvia  : %.6f %%\n', U_lluvia_total);
fprintf('Indisponibilidad total por equipos : %.6f %%\n', U_eq_total);
fprintf('INDISPONIBILIDAD TOTAL (Utotal)    : %.6f %%\n', Utotal);