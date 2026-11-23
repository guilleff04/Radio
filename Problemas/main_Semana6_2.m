%Ejercicio de ruido y CNRmin. El mecanismo de proteccion es un CAG y reflexion
clear ;clc;

%Datos: No hay  difraccion pero si reflexión
f=38e9;
d=7e4; 
Ptx=26;%dBm

lat=43.093333;lon=-1.651122;
ee_et1=40;het1=20;ee_et2=85;het2=10;
epsilon_r=15;sigma=0.01;sigma_ee=0.01;pol='V';

To=290;K_ruido= 1.38e-23;
Rb=256e6;M=64;
bn=Rb/(log2(M));

G_ant=34;%dB
g_ant=10^(G_ant/10);
Lt=0.7; %dB
lt=10^(Lt/10);
G_amp=20; % dB
g_amp=10^(G_amp/10); % UN
F_amp=3; % dB
f_amp=10^(F_amp/10); % UN
L1=10; % dB
l1=10^(L1/10); % UN
L2=8; % dB
l2=10^(L2/10); % UN
G_CAG=30; % dB
g_CAG=10^(G_CAG/10); % UN
F_CAG=6; % dB
f_CAG=10^(F_CAG/10); % UN


%a) Determinar la potencia umbral del enlace segun el diseño

[Lbf, Latm] = Calcular_Lb_std(d, f);
[Lad, caso] = Calcular_Lreflexion(d, f, het1, ee_et1, het2, ee_et2, 4/3, epsilon_r, sigma, sigma_ee, pol);
Lb=Lbf+Latm;

TH=Ptx-Lt+G_ant-Lb-Lad+G_ant-Lt;%TH=PrxCN 
fprintf('TH=%.3f',TH);

%b)Determinar la CNR a la salida de la antena(CNRA), a la salida de los terminales(CNRB) 
% y a la entrada del demulador(CNRx)
n_antena = (K_ruido*To*bn)*10^(3); % final en mW
N_antena = 10*log10(n_antena);
TH_antena = Ptx-Lt+G_ant-Lb-Lad+G_ant; %Prx_CN=TH_antena por ser un CAG
CNR_antena = TH_antena-N_antena;
fprintf('n_antena = %d mW\n', n_antena);
fprintf('N_antena = %d dBW\n', N_antena);
fprintf('TH_antena = %f dBm\n', TH_antena);
fprintf('CNR_antena = %f dB \n', CNR_antena);

T_terminales=(To/Lt+To-To/Lt);
n_terminales = K_ruido*bn*T_terminales*10^(3); % final en mW
TH_terminal = TH_antena-Lt;
CNR_terminal = TH_terminal-10*log10(n_terminales);
fprintf('n_terminales = %d mW\n', n_terminales);
fprintf('TH_terminal = %f dBm\n', TH_terminal);
fprintf('CNR_terminal = %f \n dB', CNR_terminal);

%Para calcular el ruido en el demodulador calculamos la T teniendo en cuenta todo el sistema desde D(entrada demodulador)
T_dem=(g_amp*g_CAG/(Lt*l1*l2)+(Lt-1)*g_amp*g_CAG/(Lt*l1*l2)+(f_amp-1)*g_amp*g_CAG/(l1*l2)+(l1-1)*g_CAG/(l1*l2)+(l2-1)*g_CAG/l2+(f_CAG-1)*g_CAG);
n_dem = K_ruido*bn*To*T_dem*10^(3); % final en mW
TH_dm = TH+G_amp-L1-L2+G_CAG;
CNR_D=TH_dm-10*log10(n_dem);
fprintf('n_D = %d mW\n', n_dem);
fprintf('TH_D = %f dBm\n', TH_dm);
fprintf('CNR_D = %f dB\n', CNR_D);