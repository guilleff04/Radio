clear 
clc

c=3e8; % m/s
f=38e9; % HZ
lambda=c/f; % m
Rt=earthRadius('m');
K=4/3;
To=290; % K
K_B=1.38e-23; % J/K

lat=43.093333; % º Norte
lon=-1.651122; % º Este-> Oeste

d=70e3; % m
epsilon_r=15;
sigma=0.01; % S/m
sigma_ee=0.01;
horizontal=0;

h_et1=20; % m
ee_et1=40; % m
h_et2=10; % m
ee_et2=85; % m

Ptx=26; % dBm
G_max=34; % dBi
Lt=0.7; % dB 
lt=10^(Lt/10); % UN   
Rb_t=256e6; % bps
roll_off=0.4;
M=64;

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

[Lbf, Latm] = Calcular_Lb_std(lambda, d, f);
[Lad_ref, Lad_dif_te] = Calcular_Lad_ref(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, sigma_ee, epsilon_r, sigma, horizontal);
Lb = Lbf+Latm+Lad_ref+Lad_dif_te;
fprintf('Lb = %f dB\n', Lb);

TH = Ptx-Lt+G_max-Lb+G_max-Lt; 
fprintf('TH = %f dBm\n', TH);

b_n = Rb_t/log2(M)
n_antena = (K_B*To*b_n)*10^(3); % final en mW
fprintf('n_antena = %d mW\n', n_antena);
TH_antena = Ptx-Lt+G_max-Lb+G_max;
fprintf('TH_antena = %f dBm\n', TH_antena);
N_antena = 10*log10(n_antena)
CNR_antena = TH_antena-10*log10(n_antena);
fprintf('CNR_antena = %f \n', CNR_antena);

n_terminales = K_B*b_n*(To/lt+To-To/lt)*10^(3); % final en mW
fprintf('n_terminales = %d mW\n', n_terminales);
TH_terminal = TH_antena-Lt;
fprintf('TH_terminal = %f dBm\n', TH_terminal);
CNR_terminal = TH_terminal-10*log10(n_terminales);
fprintf('CNR_terminal = %f \n', CNR_terminal);

n_dem = K_B*b_n*To*(g_amp*g_CAG/(lt*l1*l2)+(lt-1)*g_amp*g_CAG/(lt*l1*l2)+(f_amp-1)*g_amp*g_CAG/(l1*l2)+(l1-1)*g_CAG/(l1*l2)+(l2-1)*g_CAG/l2+(f_CAG-1)*g_CAG)*10^(3); % final en mW
fprintf('n_dem = %d mW\n', n_dem);
TH_dm = TH+G_amp-L1-L2+G_CAG;
fprintf('TH_dm = %f dBm\n', TH_dm);
CNR=TH_dm-10*log10(n_dem);
fprintf('CNR = %f \n', CNR);
