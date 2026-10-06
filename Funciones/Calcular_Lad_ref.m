function [Lad_ref, Lad_dif_te] = Calcular_Lad_ref(lambda, Rt, d, f, K, h_et1, ee_et1, h_et2, ee_et2, sigma_ee, epsilon_r, sigma, horizontal)
    
    %Cálculo nuevas alturas por corte del plano, distancias y ángulo de reflexion
    p = (2/sqrt(3))*(sqrt(K*Rt*(h_et1+ee_et1+h_et2+ee_et2)+((d^2)/4)));
    phi_p = acos((2*K*Rt*d*abs(h_et1+ee_et1-h_et2-ee_et2))/p^3);

    if ((h_et1+ee_et1) > (h_et2+ee_et2))
        d1 = (d/2) + p*cos((phi_p+pi)/3);
        d2 = d - d1;
        fprintf("d1 = %d m.\n", d1);
        fprintf("d2 = %d m.\n", d2);
    else
        d2 = (d/2) + p*cos((phi_p+pi)/3);
        d1 = d - d2;
        fprintf("d1 = %d m.\n", d1);
        fprintf("d2 = %d m.\n", d2);
    end

    hp_et1 = h_et1 + ee_et1 - (d1^2)/(2*K*Rt);
    hp_et2 = h_et2 + ee_et2 - (d2^2)/(2*K*Rt);
    fprintf("h'_et1 = %d m.\n", hp_et1);
    fprintf("h'_et2 = %d m.\n", hp_et2);

    phi = atan(hp_et1/d1);
    fprintf("phi = %d rad.\n", phi);

    %Cálculo d max y phi min para comprobación de caso de reflexión o difracción
    d1_max = sqrt((K*Rt+(h_et1+ee_et1))^2-(K*Rt)^2);
    d2_max = sqrt((K*Rt+(h_et2+ee_et2))^2-(K*Rt)^2);
    d_max = d1_max + d2_max;
    fprintf("d_max = %d m.\n", d_max);

    phi_min_rad = ((5400/(f*10^-6))^(1/3))*10^(-3);
    fprintf("phi_min = %d rad.\n", phi_min_rad);

    if (phi>phi_min_rad)
        %Reflexión y no difracción
        fprintf("Se produce reflexión.\n");
        Lad_dif_te = 0;
        %Desviación de rayos
        D_ref = (1+(5/(16*K))*((d2*10^(-3)*(d1*10^(-3))^2)/(d*10^(-3)*hp_et1)))^(-1/2);
        fprintf("D_ref = %d.\n", D_ref);
        %Desviación por terreno rugoso
        gamma = (4*pi*sigma_ee*sin(phi))/lambda;   
        fprintf("gamma = %d.\n", gamma);
        %Permeabilidad
        epsilon_0 = epsilon_r-j*60*sigma*lambda; 
        if imag(epsilon_0) >= 0
        fprintf('epsilon_0 = %g + %gj\n', real(epsilon_0), imag(epsilon_0));
        else
        fprintf('epsilon_0 = %g - %gj\n', real(epsilon_0), abs(imag(epsilon_0)));
        end
        %Coeficiente de reflexión para polarización horizontal y vertical
        if (horizontal == 1)                            
            R = (sin(phi)-sqrt(epsilon_0-cos(phi)^2))/(sin(phi)+sqrt(epsilon_0-cos(phi)^2));
            if imag(R) >= 0
                fprintf('R = %g + %gj\n', real(R), imag(R));
            else
                fprintf('R = %g - %gj\n', real(R), abs(imag(R)));
            end
        else
            R = (epsilon_0*sin(phi)-sqrt(epsilon_0-cos(phi)^2))/(epsilon_0*sin(phi)+sqrt(epsilon_0-cos(phi)^2));
            if imag(R) >= 0
                fprintf('R = %g + %gj\n', real(R), imag(R));
            else
                fprintf('R = %g - %gj\n', real(R), abs(imag(R)));
            end
        end
        Re = R*D_ref*exp(-(gamma^2)/2);
        if imag(Re) >= 0
        fprintf('Re = %g + %gj\n', real(Re), imag(Re));
        else
        fprintf('Re = %g - %gj\n', real(Re), abs(imag(Re)));
        end

        %Diferencia de camino entre el rayo directo y el reflejado
        delta_L = sqrt(d^2+abs(hp_et1+hp_et2)^2)-sqrt(d^2+abs(hp_et1-hp_et2)^2);  
        fprintf("delta_l = %d m.\n", delta_L);
        %Perdidas por reflexión
        Lad_ref = -20*log10(abs(1+Re*exp(-j*(2*pi*delta_L/lambda))));
        fprintf("Lad_ref = %d dB.\n", Lad_ref);
        
    else
        %Difraccion por tierra esferica
        Lad_ref = 0;
        fprintf("Se produce difracción por tierra esférica.\n");
        
        if (d<d_max)
            %Calculo para variables de funciones F y G
            a = 0.5*(d/(sqrt(h_et1+ee_et1)+sqrt(h_et2+ee_et2)))^(2);
            x = (pi/(lambda*a^2))^(1/3)*d;
            y1 = 2*(pi^2/(lambda^2*a))^(1/3)*(h_et1+ee_et1);
            y2 = 2*(pi^2/(lambda^2*a))^(1/3)*(h_et2+ee_et2);

            %Cálculo valor de difracción por tierra esferica
            m_et1et2 = (hp_et2-hp_et1)/d;
            y_d = m_et1et2*d1+hp_et1;
            c = -y_d;
            R1 = sqrt(lambda*((d1*d2)/(d)));
            v  = sqrt(2)*(c/R1);
            fprintf("v = %d.\n", v);

            %Calculo perdidas por difracción de la tierra esferica
            if (v<=-0.78)
                Lad_dif_te = 0;
                fprintf("Lad_dif_te = %d dB.\n", Lad_dif_te);
            else
                Lad_dif_te = (1+(v/0.78))*(-F(x)-G(y1)-G(y2));
                fprintf("Lad_dif_te = %d dB.\n", Lad_dif_te);
            end

        else
            %Calculo para variables de funciones F y G
            a = K*Rt;
            x = beta*(pi/(lambda*a^2))^(1/3)*d;
            y1 = 2*beta*(pi^2/(lambda^2*a))^(1/3)*(h_et1+ee_et1);
            y2 = 2*beta*(pi^2/(lambda^2*a))^(1/3)*(h_et2+ee_et2);

            %Calculo perdidas por difracción de la tierra esferica
            Lad_dif_te = -F(x)-G(y1)-G(y2);
            fprintf("Lad_dif_te = %d dB.\n", Lad_dif_te);
        end
    end
end