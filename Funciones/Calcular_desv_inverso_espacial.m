function [F0_01, q1, q2]=Calcular_desv_inverso_espacial(f, K, Rt, R0_01, k_g, alfa, h_r, h_nm, theta, lat, F_q)
    
    %Cálculo desvanecimiento superado en el 0.01% de un año medio 
    gamma_r = k_g*R0_01^(alfa); % dB/km
    fprintf('gamma_r = %f dB/km\n', gamma_r);
    
    if (theta >= 5) % thetha en grados
        L_s = (h_r-h_nm)/sind(theta);   % h_r y h_nm en km
    else
        L_s = (2*(h_r-h_nm))/(sqrt(sind(theta)^2+(2*(h_r-h_nm))/(K*(Rt*10^(-3)))+sind(theta))); % Rt en km
    end

    L_g = L_s*cosd(theta);
    r0_01 = 1/(1+0.78*sqrt(L_g*gamma_r/(f*10^(-9)))-(0.38*(1-exp(-2*L_g)))); % f en GHz y L_g en km

    if ((atand((h_r-h_nm)/(L_g*r0_01))) >= theta) % thetha en grados
        L_r = L_g*r0_01/cosd(theta);
    else
        L_r = (h_r-h_nm)/sind(theta);
    end

    if (abs(lat) >= 36) 
        epsilon = 0;
    else
        epsilon = 36-abs(lat);
    end

    v0_01 = 1/(1+sqrt(sind(theta))*((31*(1-exp(-(theta)/(1+epsilon)))*sqrt(L_r*gamma_r))/((f*10^(-9))^2)-0.45));
    d_eff = L_r*v0_01; % d_eff en km 
    fprintf('d_eff = %f km\n', d_eff);
    F0_01 = gamma_r*d_eff;
    fprintf('F0_01 = %f dB\n', F0_01);

    A = -0.655+0.045*log(F0_01);
    B = F_q*0.01^(A)/F0_01;
    aux1 = A+0.033*log(0.01);
    aux2 = log(B);
    x1 = (aux1+sqrt(aux1^2-4*0.033*aux2))/0.066;
    x2 = (aux1-sqrt(aux1^2-4*0.033*aux2))/0.066;

    q1=exp(x1);
    fprintf("q1 = %f  \n", q1);
    q2=exp(x2);
    fprintf("q2 = %f  \n", q2);
end 