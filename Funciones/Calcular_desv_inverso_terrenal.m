function [F0_01, q1, q2]=Calcular_desv_inverso_terrenal(f, d, R0_01, k_g, alfa, F_q)
    
    %Cálculo desvanecimiento superado en el 0.01% de un año medio     
    gamma_r = k_g*R0_01^(alfa);
    fprintf('gamma_r = %f dB/km\n', gamma_r);
    d_eff = (d*10^(-3))/(0.477*(d*10^(-3))^0.633*R0_01^(0.073*alfa)*(f*10^(-9))^0.123-(10.579*(1-exp(-0.024*(d*10^(-3)))))); % d en km y f en GHz
    fprintf('d_eff = %f km\n', d_eff);
    F0_01 = gamma_r*d_eff;
    fprintf('F0_01 = %f dB\n', F0_01);

    %Cálculo desvanecimiento superado en el q% de un año medio
    if (f>= 10^9)
        C0 = 0.12+0.4*log10(((f*10^(-9))/10)^0.8);    % f en GHz
    else
        C0 = 0.12;
    end
    C1 = 0.07^C0*0.12^(1-C0);
    C2 = 0.855*C0+0.546*(1-C0);
    C3 = 0.139*C0+0.043*(1-C0);
    fprintf("C0 = %f \nC1 = %f \nC2 = %f \nC3 = %f \n", C0, C1, C2, C3);
    
    q1=10^((-C2+sqrt(C2^2-4*C3*log10(F_q/(F0_01*C1))))/(2*C3));
    fprintf("q1 = %f %% \n", q1);
    q2=10^((-C2-sqrt(C2^2-4*C3*log10(F_q/(F0_01*C1))))/(2*C3));
    fprintf("q2 = %f %% \n", q2);
    
end 