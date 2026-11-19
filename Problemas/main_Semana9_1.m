%Atenuador Variable como mecanismo de proteccion
clear all;clc;
%Datos
f=18e9;
K=0.07708; 
alpha=1.0025; 
d_vanos=[25e3 19e3];
d=sum(d_vanos);
Lt=1; lt=10^(Lt/10);
G_antena=34.6;
lat=41.41316;lon= 141.03075;
TH=-98;%dBm

MTTR=4;MTBF=589900;
Utotal=0.01;

Rb_info=155e6;M=64;codigo=5/7;
Rb=Rb_info/codigo;
Bn=(Rb/log2(M));

%a)Calcula la Ptx en cada vano

%Calculamos la indisponibilidad por lluvia en cada vano
Ueq=4*100*MTTR/(MTBF+MTTR);
qtotal=0.01-Ueq;
for i=1:length(d_vanos)
   q(i)=d_vanos(i)*(qtotal/d);
end
%Calculamos la potencia transmitida para el primer vano
%Prx_CN=TH+MD=TH+Fq
   [Lbf(1),Latm(1)]= Calcular_Lb_std(d_vanos(1),f);
[Rp,~,~,~,~] = itur_p0837_7_annex1(0.01,lat,lon,0);
Fq1 = desv_lluvia_terrenal(f, d_vanos(1), Rp, K, alpha, q(1));
Ptx=TH+Fq1+Latm(1)+Lbf(1)-2*G_antena+2*Lt; fprintf("Potencia transmitida en el primer vano: %.2f dBm\n",Ptx);

%Calculamos la potencia transmitida para el segundo vano
% 1. Distancias de los subtramos
d_BC = 7e3;  % 7 km
d_CD = 12e3; % 12 km

% 2. Pérdidas en espacio libre y gases para cada subtramo
[Lbf_BC, Latm_BC] = Calcular_Lb_std(d_BC, f);
[Lbf_CD, Latm_CD] = Calcular_Lb_std(d_CD, f);

% 3. Parámetros del Repetidor Pasivo (Reflector)
angulo_deg = 43; 
angulo_rad = angulo_deg * pi / 180;
S_geom = 1.5; % m^2
rendimiento = 0.92;

% Cálculo de la superficie efectiva y ganancia del reflector
S_ef = S_geom * cos(angulo_rad / 2);
lambda = 3e8 / f;
G_rp = 10 * log10((4 * pi / lambda^2) * S_ef);

% Pérdidas del rendimiento y pérdida total equivalente del repetidor
L_eta = 10 * log10(1 / rendimiento);
L_rp = -2 * G_rp + L_eta; 

fprintf("Ganancia del reflector pasivo (G_rp) : %.2f dB\n", G_rp);
fprintf("Pérdida equivalente del repetidor (L_rp) : %.2f dB\n", L_rp);

% 4. Atenuación básica total del Vano 2 (sin lluvia)
L_total2 = Lbf_BC + Latm_BC + L_rp + Lbf_CD + Latm_CD;

% 5. Desvanecimiento por lluvia del Vano 2 
% Aquí SÍ se usa la distancia total del vano de 19 km (d_vanos(2)) 
Fq2 = desv_lluvia_terrenal(f, d_vanos(2), Rp, K, alpha, q(2));

% 6. Cálculo de la Potencia Transmitida (Ptx2)
% Ecuación: PrxCN = Ptx2 - 2*Lt + 2*G_antena - L_total2 = TH + MD2
Ptx2 = TH + Fq2 + L_total2 - 2 * G_antena + 2 * Lt; 

fprintf("Potencia transmitida en el segundo vano (Ptx2): %.2f dBm\n", Ptx2);