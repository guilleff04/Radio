%% --- INDISPONIBILIDAD SATELITAL ---
clc 
clear

% --- CONSTANTES ----
c=3e8; % m/s
Rt=earthRadius('m'); % m
K=4/3;
K_B=1.38e-23; % J/K
To=290; % ºK
p=0.01; % %

% --- Parametros radioenlace ---
d=39e6; % m
f_up=14e9; % Hz
lambda_up=c/f_up;
f_down=12e9; % Hz
lambda_down=c/f_down;
lat=41.41316; % ºN
Latm=0.5; % dB
Lad_asc=1.5; % dB
Lad_des=1.25; % dB

% --- Parametros satelites ---
Flujo_in_sat=-98; % dBW/m2
PIRE_out_total=52; % dBW
G_T=10; % dB

% --- Parametros antenas ---
G_max=40; % dB
T_a=22; % K

Lt=0.3; % dB
lt=10^(Lt/10);
T_t=To*(lt-1); % K

G_LNA=40; % dB
g_LNA=10^(G_LNA/10);
F_LNA=0.5; % dB
f_LNA=10^(F_LNA/10);
T_LNA=To*(f_LNA-1); % K

% --- Ruido ---
Eb_No_min=11.5; % dB

Rb_1=3e6*6/5; % bps
Rb_2=5e6*6/5; % bps
Rb_3=10e6*6/5; % bps
M=4;
alfa=0.4;
Rb_info_1=3e6; % bps
Rb_info_2=5e6; % bps
Rb_info_3=10e6; % bps

% Cálculo de la PIRE para cada estación
b_1=(1+alfa)*Rb_info_1*6/5/log2(M)
b_2=(1+alfa)*Rb_info_2*6/5/log2(M)
b_3=(1+alfa)*Rb_info_3*6/5/log2(M)
b_total=4*b_1+3*b_2+b_3

PIRE_total=Flujo_in_sat+10*log10(4*pi*d^2)+Lad_asc+Latm
PIRE_1=PIRE_total+10*log10(b_1/(b_total))
PIRE_2=PIRE_total+10*log10(b_2/(b_total))
PIRE_3=PIRE_total+10*log10(b_3/(b_total))

% Calculo G/T de las estaciones terrenas
T_eq_ant=T_a+T_t+T_LNA*lt
G_T_ET=G_max-10*log10(T_eq_ant)

% Con IBO y OBO
IBO=-4;
OBO=-1.3;
CNoR_sat=83;

[Lbf_up, ~] = Calcular_Lb_std(lambda_up, d, f_up);
CNoR_up_1=PIRE_1+IBO-Lbf_up-Latm-Lad_asc+G_T-10*log10(K_B)
CNoR_up_2=PIRE_2+IBO-Lbf_up-Latm-Lad_asc+G_T-10*log10(K_B)
CNoR_up_3=PIRE_3+IBO-Lbf_up-Latm-Lad_asc+G_T-10*log10(K_B)

PIRE_out_1=PIRE_out_total+10*log10(b_1/(b_total))+OBO
PIRE_out_2=PIRE_out_total+10*log10(b_2/(b_total))+OBO
PIRE_out_3=PIRE_out_total+10*log10(b_3/(b_total))+OBO
[Lbf_down, ~] = Calcular_Lb_std(lambda_down, d, f_down);
CNoR_down_1=PIRE_out_1-Lbf_down-Latm-Lad_des+G_T_ET-10*log10(K_B)
CNoR_down_2=PIRE_out_2-Lbf_down-Latm-Lad_des+G_T_ET-10*log10(K_B)
CNoR_down_3=PIRE_out_3-Lbf_down-Latm-Lad_des+G_T_ET-10*log10(K_B)

CNoR_total_1=10*log10(((10^(CNoR_up_1/10))^(-1)+(10^(CNoR_sat/10))^(-1)+(10^(CNoR_down_1/10))^(-1))^(-1))
CNoR_total_2=10*log10(((10^(CNoR_up_2/10))^(-1)+(10^(CNoR_sat/10))^(-1)+(10^(CNoR_down_2/10))^(-1))^(-1))
CNoR_total_3=10*log10(((10^(CNoR_up_3/10))^(-1)+(10^(CNoR_sat/10))^(-1)+(10^(CNoR_down_3/10))^(-1))^(-1))

% Comprobacion calidad y ancho de banda
CNoR_OBJ_1=Eb_No_min+10*log10(Rb_info_1)
CNoR_OBJ_2=Eb_No_min+10*log10(Rb_info_2)
CNoR_OBJ_3=Eb_No_min+10*log10(Rb_info_3)

% Indisponibilidad por lluvia
F0_01_asc=10;
F0_01_des=8;
q_asc=0.005;
q_des=0.05;

F_q_asc = F0_01_asc*(q_asc/0.01)^(-0.655-0.033*log(q_asc)+0.045*log(F0_01_asc))
F_q_des = F0_01_des*(q_des/0.01)^(-0.655-0.033*log(q_des)+0.045*log(F0_01_des))