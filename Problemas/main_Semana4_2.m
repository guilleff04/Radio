%Ejercicio con reflexión y atenuador variabe, siempre trabajamos en Media Frecuencia, es lo mas barato
clear ;clc;

%Datos problema:
f=38.5e9;
Lt=2; %dB
 G=46.3;%dB
pol='V'; 
d=20e3;%m
Ptx=12; %dBm
TH= -80; %dBm

sigma=5; epsilon_r=70;sigma_ee=0;
ee_et1=18;het1=4;ee_et2=51;het2=4;

%Determinar la Prx, asumiendo que la antena está desapuntada 0.35º respecto a la máxima radiación de la antena transmisora, y que se utiliza un atenuador variable como mecanismo de protección frente a desvanecimientos
[Lbf,Latm]=Calcular_Lb_std(d, f);
[Lad, caso] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, 4/3, epsilon_r, sigma, sigma_ee, pol);
Lb=Lbf+Lad+Latm; %Pérdidas básicas en CN

%Le quitamos 3 dB a la potencia recibida, ya que la antena está desapuntada 0.35º respecto a la máxima radiación de la antena transmisora
Prx_CN=Ptx- Lt +G -Lb +G -3 - Lt; 


%Determinar el MD del mecanismo de protección frente a desvanecimientos del apartado a

MD=Prx_CN-TH; 

%Determinar la intensidad de la lluvia superada en el 0.01% y porcentaje de lluvia anual medio 
[Rp,P0,Rp_m,~,~] = itur_p0837_7_annex1(0.01,37.5990,24.9057,0);