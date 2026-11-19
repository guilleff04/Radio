%APTC mecanismo de proteccion 35.8 < Ptx < 51.3 dBm
clc;clear all;
ee_et1=460;het1=15;ee_et2=530;het2=27;
d1=[11.750 22.3 30.40 37.6];
d=46e3;%Km
ee=[455 486 493 527];
f=23e9;
Lt=1.1;
Gmax=39.1;
Ptx=35.8;%dBm
pol='H';

M=32;
Rb_info=256e6*(4/7);
B = (Rb_info / log2(M));
degradacion=1.25;

To=290;
K_ruido=1.38e-23;
lt=10^(Lt/10);
F_rx=4;
f_rx=10^(F_rx/10);
T_t=To*(lt-1);
T_rx=To*(f_rx-1);
T_eq=(To/lt)+(T_t/lt)+(T_rx)%Temperatura equivalente del sistema
no=K_ruido*T_eq*B %W
No=10*log10(no)+30 %dBm

[Lbf, Latm] = Calcular_Lb_std(d, f);
Ldif = Calcular_Ldifraccion(d1, ee_et1, ee_et2, ee, d, f, het1, het2, 4/3);

Prx_CN=Ptx-Lt+Gmax-Lbf-Latm-Ldif +Gmax-Lt %dBm
Eb_No_real=Prx_CN-No-10*log(Rb_info)
Eb_No_ideal=Eb_No_real-degradacion
