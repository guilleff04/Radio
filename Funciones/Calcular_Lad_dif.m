function [Lad_dif] = Calcular_Lad_dif(lambda, Rt, d, K, h_et1, ee_et1, h_et2, ee_et2, do1, eeo, Uni)

    %Declaración vectores
    n = length(do1);
    b = zeros(n ,1);
    m_et1et2 = zeros(n ,1);
    m_et1mx = -Inf(n ,1); %-Inf para que los obstaculos que no difractan nunca sean el maximo
    m_et2mx = -Inf(n ,1);
    y = zeros(n ,1);
    c = zeros(n ,1);
    R1 = zeros(n ,1);
    v = zeros(n ,1);
    est = strings(n, 1);

    si_difractan = 0;
    no_difractan = 0;

    %Calculo de la difracción para cada obstáculo
    for i = 1 : length(do1)

        d2 = d-do1(i);
        b(i) = (do1(i)*d2)/(2*K*Rt);
        m_et1et2(i) = (h_et2+ee_et2-h_et1-ee_et1)/d;
        y(i) = m_et1et2(i)*do1(i)+h_et1+ee_et1;
        c(i) = eeo(i)+b(i)-y(i); 
        R1(i) = sqrt(lambda*((do1(i)*d2)/(do1(i)+d2)));
        v(i) = sqrt(2)*(c(i)/R1(i));

        if (v(i)>-0.78)
            est(i) = "Si Difracta";
            si_difractan = si_difractan + 1;

        else
            est(i) = "No Difracta";
            no_difractan = no_difractan + 1;
        end

    end

    %Resultados de la difracción
    %TablaResultados = table(do1, eeo, m_et1et2, y, b, c, R1, v, est, 'VariableNames', {'do1(m)', 'eeo(m)', 'met1et2', 'y', 'b', 'c', 'R1', 'v', 'Estado'});

    %disp(TablaResultados);


    if (Uni == 1)
        si_difractan=1; %Solo difracta 1
        est(1) = "No Difracta"; %Al ser posible obst redondeado solo hay 3 obst, por lo que solo difracta el del medio, ni el primero ni el ultimo
        est(end) = "No Difracta";
    end

    switch si_difractan
        %No difractan
        case 0
            Lad_dif = 0;
            fprintf("Lad_dif = %f dB.\n", Lad_dif);

        %Difracta un obstáculo
        case 1
            for i = 1 : length(do1)
                if(est(i) == "Si Difracta")
                    Lad_dif = 6.9+20*log10(sqrt((v(i)-0.1)^2+1)+v(i)-0.1);
                    fprintf("Lad_dif = %f dB.\n", Lad_dif);
                end
            end
        %Difractan más de un obstáculo
        otherwise

            %Cálculo pendiente dela et a cada obstaculo
            for i = 1 : length(do1)
                if(est(i) == "Si Difracta")
                    m_et1mx(i) = (eeo(i)+b(i)-h_et1-ee_et1)/do1(i);
                    fprintf("m_et1mx (%d) = %f.\n", i, m_et1mx(i));
                end
            end

            %Busca el obstáculo con la pendiente máxima de la et1
            [~, aux1] = max(m_et1mx);
            fprintf("m_et1mx = %f.\n", m_et1mx(aux1));
            

            %Comprobación de la pendiente entre la et1 y la et2 con la pendiente máxima de la et1
            if (m_et1et2 >= m_et1mx(aux1))
                %Cálculo perdidas de cuchillo cuando la pendiente entre la et1 y la et2 es mayor a la pendiente máxima de la et1
                Lcu = 6.9+20*log10(sqrt((v(aux1)-0.1)^2+1)+v(aux1)-0.1);
                fprintf("Lcu = %f dB.\n", Lcu);

            else
                %Cálculo pendiente de la et2 a cada obstaculo
                for i = 1 : length(do1)
                    if(est(i) == "Si Difracta")
                        m_et2mx(i) = (eeo(i)+b(i)-h_et2-ee_et2)/(d-do1(i));
                        fprintf("m_et2mx (%d) = %f.\n", i, m_et2mx(i));
                    end
                end

                %Busca el obstáculo con la pendiente máxima de la et2
                [~, aux2] = max(m_et2mx);
                fprintf("m_et2mx = %f.\n", m_et2mx(aux2));

                %Cálculo de la distancia, altura y difracción ficticia del obstáculo
                do1_fic = (m_et2mx(aux2)*d+ee_et2+h_et2-ee_et1-h_et1)/(m_et1mx(aux1)+m_et2mx(aux2));
                fprintf("do1_fic = %f m.\n", do1_fic);
                ee_fic = m_et1mx(aux1)*do1_fic+ee_et1+h_et1;
                fprintf("ee_fic = %f m.\n", ee_fic);
                c_fic = ee_fic - (m_et1et2(1)*do1_fic + h_et1 + ee_et1);
                fprintf("c_fic = %f m.\n", c_fic);
                R1_fic = sqrt(lambda*((do1_fic*(d-do1_fic))/d));
                v_fic = sqrt(2)*(c_fic/R1_fic);

                %Cálculo perdidas de cuchillo cuando la pendiente entre la et1 y la et2 es menor a la pendiente máxima de la et1
                Lcu = 6.9 + 20*log10(sqrt((v_fic-0.1)^2+1) + v_fic-0.1);
                fprintf("Lcu = %f dB.\n", Lcu);
            end

            %Cálculo de la difracción total con la formula de ITU-R P.526-15 (aproximación de la difracción múltiple)
            Lad_dif = Lcu+(1-exp(-Lcu/6))*(10+0.02*d*10^(-3));
            fprintf("Lad_dif = %f dB.\n", Lad_dif);
        
    end
end