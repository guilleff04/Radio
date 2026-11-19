
f=38e9;
d_vanos_1=[15e3 13e3 16e3];
d_vanos_2=[15e3 24e3];
K=0.4001; 
alpha=0.8816;
lat=41.0504;
lon=-5.3843;

Rb=155e6;
degradacion=1.2;

Lt=1.8;
G=33.4;
MD=48;%CAG

%Equipos
MTTR=6;MTBF=42.850;
Ueq=5*100*MTTR/(MTBF+MTTR); %tenemos 5 equipos.

%Repetidor pasivo
angulo_deg = 119; 
angulo_rad = angulo_deg * pi / 180;
S_geom=1;
rendimiento=0.90;
lambda = 3e8 / f;
Sef = S_geom * cos(angulo_rad / 2);
G_rp = 10 * log10((4 * pi / lambda^2) * Sef);

%Ruido ,figuras de ruido
F_receptor=9; f_receptor=10^(F_receptor/10);
Eb_no_min=15;

%Calidad de disponibilidad total para el radioenlace 1(3 vanos)
[Rp,~,~,~,~] = itur_p0837_7_annex1(0.01,lat,lon,0);

for i=1:3
    q(i) = q_terrenal(f, d_vanos_1(i), Rp, K, alpha, MD);

end
Utotal_enlace1=sum(q)+Ueq;
