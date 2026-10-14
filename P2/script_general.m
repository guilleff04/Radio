clc
clear 
close all

%% DIPOLO 1
%frecuencia mínima de trabajo
minfreq=88e6;  
%frecuencia máxima de trabajo
maxfreq=108e6; 
% para simular el comportamiento de la antena consideraremos 10 valores de frecuencia            % desde el valor mínimo al máximo
stepfreq=(maxfreq-minfreq)/10; 
barrido=minfreq:stepfreq:maxfreq;
% calculamos la frecuencia central
freq=(maxfreq+minfreq)/2; 
% la antena se trata de un dipolo
tipo=1; 
% Definición de parámetros físicos de la antena
lambda=(3e8/freq); 
heigthDP=lambda/2; % Altura de 1.5306 m
widthDP=lambda/200; %Ancho de 0.0153 m
% Definición de la antena a simular
DP1=dipole('Length',heigthDP,'Width',widthDP,'Tilt',0,'TiltAxis',[1 0 0]); % No tocar, genera un objeto tipo antena
% representa resultados gráficos 3D y 2D en polares
PARAM_DP1g = estudiar_antena_completo(DP1, freq,barrido,tipo,1); 
PARAM_DP1g.XPD=xpd_antena(DP1, freq,tipo,1);
% proporciona resultados numéricos D/G, Z y XPD
PARAM_DP1n = estudiar_antena_completo(DP1, freq,barrido,tipo,0);
PARAM_DP1n.XPD=xpd_antena(DP1, freq,tipo,0);

%% OPTIMIZACION
% Se define el parámetro que se va a optimizar
recorte=0.9:0.02:1;  
% Inicializamos a ceros los ejes de la figura que representa el proceso de optimización
ejex=zeros(1,length(recorte)); 
%Definimos el 
ejey=zeros(1,length(recorte)); 
% Se simula el dipole para cada valor del parámetro a optimizar
for ind=1:length(recorte)
    heigthDP_aux=recorte(ind)*(lambda/2); %modificamos la longitud del dipolo
    DP_aux=dipole('Length',heigthDP_aux,'Width',widthDP,'Tilt',0,'TiltAxis',[1 0 0]);
   % Sólo queremos resultados numéricos para representar el proceso de optimización
    PARAM_DP_aux = estudiar_antena_completo(DP_aux, freq,barrido,tipo,0);
    % En el eje x se representan los valores del parámetro a optimizar
    ejex(ind)=recorte(ind);
    % En el eje y se representan los valores absolutos de la parte imaginaria de la impedancia          
    % de la antena
    ejey(ind)=abs(imag(PARAM_DP_aux.Z));
end
% Resultado de la optimizacion
figure();
plot(ejex,ejey)
 
 %% DIPOLO 2 DIPOLO OPTIMIZADO
recorte_def=0.96;
heigthDP2=recorte_def*(lambda/2);
DP2=dipole('Length',heigthDP2,'Width',widthDP,'Tilt',0,'TiltAxis',[1 0 0]);
PARAM_DP2g = estudiar_antena_completo(DP2, freq,barrido,tipo,1); 
PARAM_DP2g.XPD=xpd_antena(DP2, freq,tipo,1);
PARAM_DP2n = estudiar_antena_completo(DP2, freq,barrido,tipo,0);
PARAM_DP2n.XPD=xpd_antena(DP2, freq,tipo,0);

%% BOCINA 
clc 
clear 
close all

minfreq=(10125)*1e6;
maxfreq=(11700)*1e6;
stepfreq=(maxfreq-minfreq)/10;
freq=(maxfreq+minfreq)/2;
barrido=minfreq:stepfreq:maxfreq;
% la antena se trata de una bocina
tipo=4;
% Se define una antena de bocina óptima para la frecuencia central (ya está optimizada)
BOC=design(horn,freq);
% representa resultados gráficos 2D en cartesianas
PARAM_BOCg = estudiar_antena_completo(BOC, freq,barrido,tipo,1); 
PARAM_BOCg.XPD=xpd_antena(BOC, freq,tipo,1);
% proporciona resultados numéricos D/G y XPD
PARAM_BOCn = estudiar_antena_completo(BOC, freq,barrido,tipo,0);
PARAM_BOCn.XPD=xpd_antena(BOC, freq,tipo,0);

%% DIPOLO DOBLADO
close all
clc
clear
minfreq=450e6;
maxfreq=470e6;
stepfreq=(maxfreq-minfreq)/10;
freq=(maxfreq+minfreq)/2;
barrido=minfreq:stepfreq:maxfreq;
tipo=1;
DP_E=design(dipoleFolded,freq);
DP_E.Tilt=90;
DP_E.TiltAxis=[0 0 1];
PARAM_DPE =estudiar_antena_completo(DP_E, freq,barrido,tipo,1); 
PARAM_DPE.XPD =xpd_antena(DP_E, freq,tipo,1);
dimensionesDP=DP_E.Length*100;

%% ANTENA YAGI
close all
clc
clear
minfreq=450e6;
maxfreq=470e6;
stepfreq=(maxfreq-minfreq)/10;
freq=(maxfreq+minfreq)/2;
barrido=minfreq:stepfreq:maxfreq;
DP_E=design(dipoleFolded,freq);
tipo=2;
lambda=(3e8/freq);
factor_L_DP_R=1.05; %Factor 5% mayor que la distancia del Dipolo Doblado
factor_L_DP_D=0.95;
factor_D_DP_R=0.2;%Factor  
factor_D_DP_D=0.175;
Dr=factor_D_DP_R*lambda;
Lr=factor_L_DP_R*DP_E.Length;
Dd=factor_D_DP_D*lambda;
Ld=factor_L_DP_D*DP_E.Length;
YAGI=yagiUda('Exciter',DP_E,'NumDirectors',5,'DirectorLength',Ld,'DirectorSpacing',Dd,'ReflectorLength',Lr,'ReflectorSpacing',Dr,'Tilt',[90 90],'TiltAxis',[0 1 0;1 0 0]);
PARAM_YAGI = estudiar_antena_completo(YAGI, freq,barrido,tipo,1);
PARAM_YAGI.XPD =xpd_antena(YAGI, freq,tipo,1);
PARAM_YAGIn = estudiar_antena_completo(YAGI, freq,barrido,tipo,0);
PARAM_YAGIn.XPD =xpd_antena(YAGI, freq,tipo,0);
dimensionesYagi = [Dr+5*Dd max([Lr,Ld])]*100;

%% PARCHE
clear
close all
clc
minfreq=1900e6; 
maxfreq=2500e6;
stepfreq=(maxfreq-minfreq)/10;
freq=(maxfreq+minfreq)/2;
barrido=minfreq:stepfreq:maxfreq;
tipo=3;
estrcutura_dielectrico=dielectric('Air'); 
lef=3e8/(sqrt(estrcutura_dielectrico.EpsilonR)*freq);
Lpatch=0.5*lef;
Wpatch=0.5*lef;
grosor_patch=0.01*lef;
Lmasa=lef;
Wmasa=lef;
alimentacion=[0.0138,0];
PARCHE1 = patchMicrostrip('Length',Lpatch, 'Width',Wpatch,'Height',grosor_patch, 'Substrate',estrcutura_dielectrico,'GroundPlaneLength',Lmasa, 'GroundPlaneWidth',Wmasa,'FeedOffset',alimentacion);
PARCHE1.Tilt=90;
PARCHE1.TiltAxis=[0 1 0];
PARAM_PARCHE1 = estudiar_antena_completo(PARCHE1, freq, barrido,tipo,1);
PARAM_PARCHE1.XPD = xpd_antena(PARCHE1, freq,tipo,1);
PARAM_PARCHE1n = estudiar_antena_completo(PARCHE1, freq, barrido,tipo,0);
PARAM_PARCHE1n.XPD = xpd_antena(PARCHE1, freq,tipo,0);
dimensionesPARCHE1=[Lpatch Wpatch;Lmasa Wmasa]*100;

%% OPTIMIZACIÓN PARCHE
close all
clc
Lpatch_opt=[0.4:0.1:0.6]*lef;
Wpatch_opt=[0.4:0.1:0.6]*lef;
ejey=Lpatch_opt;
ejex=Wpatch_opt;
ejez=zeros(length(ejey),length(ejex));
for y=1:length(Lpatch_opt)
    for x=1:length(Wpatch_opt)
        Lpatch=Lpatch_opt(y);
        Wpatch=Wpatch_opt(x);
        grosor_patch=0.01*lef;
        Lmasa=lef;
        Wmasa=lef;
        alimentacion=[0.0138,0];
        PARCHE_OPT = patchMicrostrip('Length',Lpatch, 'Width',Wpatch,'Height',grosor_patch, 'Substrate',estrcutura_dielectrico,'GroundPlaneLength',Lmasa, 'GroundPlaneWidth',Wmasa,'FeedOffset',alimentacion);
        PARCHE_OPT.Tilt=90;
        PARCHE_OPT.TiltAxis=[0 1 0];
        PARAM_PARCHE_OPT = estudiar_antena_completo(PARCHE_OPT, freq, freq,tipo,0);
        ejez(y,x)=abs(imag(PARAM_PARCHE_OPT.Z));
    end
end
figure();
imagesc(ejex,ejey,ejez)
ax = gca;
ax.YLabel.String = 'Lpatch';
ax.XLabel.String = 'Wpatch';
colorbar

%% PARCHE OPTIMIZADO
clear
close all
clc
minfreq=1900e6; 
maxfreq=2500e6;
stepfreq=(maxfreq-minfreq)/10;
freq=(maxfreq+minfreq)/2;
barrido=minfreq:stepfreq:maxfreq;
tipo=3;
estrcutura_dielectrico=dielectric('Air'); %aire
lef=3e8/(sqrt(estrcutura_dielectrico.EpsilonR)*freq);
Lpatch=0.06818 ;
Wpatch=0.0818182;
grosor_patch=0.01*lef;
Lmasa=lef; 
Wmasa=lef;
alimentacion=[0.0138 0];
PARCHE2 = patchMicrostrip('Length',Lpatch, 'Width',Wpatch,'Height',grosor_patch, 'Substrate',estrcutura_dielectrico,'GroundPlaneLength',Lmasa, 'GroundPlaneWidth',Wmasa,'FeedOffset',alimentacion);
PARCHE2.Tilt=90;
PARCHE2.TiltAxis=[0 1 0];
PARAM_PARCHE2 = estudiar_antena_completo(PARCHE2, freq, barrido,tipo,1);
PARAM_PARCHE2.XPD = xpd_antena(PARCHE2, freq,tipo,1);
PARAM_PARCHE2n = estudiar_antena_completo(PARCHE2, freq, barrido,tipo,0);
PARAM_PARCHE2n.XPD = xpd_antena(PARCHE2, freq,tipo,0);
dimensionesPARCHE2=[Lpatch Wpatch;Lmasa Wmasa]*100;

%% PARABÓLICA
clear
close all
clc
minfreq=10.125e9;
maxfreq=11.7e9;
stepfreq=(maxfreq-minfreq)/10;
freq=(maxfreq+minfreq)/2;
barrido=minfreq:stepfreq:maxfreq;
tipo=4;
BOC=design(horn,freq);
BOC.Tilt=90;
BOC.TiltAxis=[0 1 0];

PBL=design(reflectorParabolic,freq);
PBL.Exciter=BOC;
PBL.Tilt=90;
PBL.TiltAxis=[0 1 0];
PBL.Radius=0.9/2;
PBL.FocalLength=PBL.Radius; 
PARAM_PBL = estudiar_antena_completo(PBL, freq,barrido,tipo,1);
PARAM_PBL.XPD = xpd_antena(PBL, freq,tipo,1);
PARAM_PBLn = estudiar_antena_completo(PBL, freq,barrido,tipo,0);
PARAM_PBLn.XPD = xpd_antena(PBL, freq,tipo,0);
dimensionesPBL= [PBL.Radius*2 PBL.FocalLength]*100;