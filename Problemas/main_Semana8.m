%Indisponibilidad con vanos, atenuador variable como mecanismo de proteccion
clear all;clc;

%Contantes
To=290;
K_ruido=1.38e-23;
%Datos del problema
f=52e9;%frecuencia en Hz
Lt=1.1;%Pérdidas en los terminales en dB
lt=10^(Lt/10);
F_receptor=6;
f_receptor=10^(F_receptor/10);
T_t=To*(lt-1);
T_rx=To*(f_receptor-1);

G=45;%ganancia de la antena en dB
PIRE=60;%dBW
dt=35e3;%distancia total entre las estaciones terminales en metros
d_secciones=[23e3 12e3];%distancia de cada sección en metros
d_vanos=[15e3 8e3 12e3];%distancia vanos
MTTR=40;MTBF=2*10^6;%tiempo medio de reparación y tiempo medio entre fallos en horas
N_eq=[1.5 1.5 2]; %Nº equipos en cada vano
Rp=38; %mm/h , promedio de lluvia para q=0.01%
degradacion=1.5;
Rb_info=15e6;
alpha=0.7783;
K=0.6901;
%Determina la calidad de disponibilidad para una BER máxima de 10^-4 (Eb/No=15dB)

Eb_No_Real=15+degradacion;%dB
T_eq=(To/lt)+(T_t/lt)+(T_rx);%Temperatura equivalente del sistema
no_demodulador=K_ruido*T_eq;%Potencia de ruido en W
No_demodulador=10*log10(no_demodulador)+30;%Potencia de ruido en dBm
TH=Eb_No_Real+10*log10(Rb_info)+No_demodulador;%Potencia de umbral en dBm

for i=1:length(d_vanos)
    [Lbf(i),Latm(i)]= Calcular_Lb_std(d_vanos(i),f);
    Lb(i)=Lbf(i)+Latm(i);
    Prx_CN(i)=PIRE+30+G-Lt-Lb(i);%Potencia recibida en dBm
    Fq(i)=Prx_CN(i)-TH;%Margen de disponibilidad en dB, MD=Fq, siendo q=0.01%
    q(i)=q_terrenal(f,d_vanos(i),Rp,K,alpha,Fq(i));%Porcentaje de indisponibilidad por lluvia
    Ueq(i)=N_eq(i)*(MTTR*100)/(MTBF+MTTR);%Indisponibilidad de cada vano
end

 Utotal=sum(Ueq)+sum(q);%Indisponibilidad total del radioenlace