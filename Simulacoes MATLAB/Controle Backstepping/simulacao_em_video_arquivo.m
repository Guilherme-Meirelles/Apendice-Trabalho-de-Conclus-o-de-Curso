%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Como usar no MATLAB:
%   1) Carregue o arquivo .mat (ou rode o Simulink) e clique em Run (F5), OU
%   2) Chame na Command Window: mobile_robot_LF_leader_video_2(qref, qrob)
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
function mobile_robot_LF_leader_video_2(ref, r1)
close all

% Busca automática no Workspace caso o usuário clique em Run sem passar argumentos
if nargin < 2
    [ref, r1] = get_workspace_vars();
end

ref_vals = extract_values(ref);
r1_vals  = extract_values(r1);

% 1. Criar a figura e configurar o arquivo de vídeo antes do loop
fig = figure('Color', 'w'); % Fundo branco para o vídeo ficar limpo
v = VideoWriter('simulacao_2d.mp4', 'MPEG-4');
v.FrameRate = 30; % Quadros por segundo
open(v);
cleanupObj = onCleanup(@() close(v)); % Garante que o arquivo feche mesmo se interrompido

%% =========== Set the parameters =======
T = 0.01; % Sampling Time
k = 2;    % Sampling counter

xr1(k-1) = r1_vals(1, 1); % initialize state x
yr1(k-1) = r1_vals(1, 2); % initialize state y
tr1(k-1) = r1_vals(1, 3); % initialize state theta

tfinal = 10; % final simulation time
t = 0;       % initialize time
max_samples = size(r1_vals, 1); % Evita erro de índice estourado

%% =========== The main loop ==========
while (t <= tfinal) && (k*10 <= max_samples) && isvalid(fig)
    t = t + T; % increase the time
    
    xr1(k) = r1_vals(k*10, 1);
    yr1(k) = r1_vals(k*10, 2);
    tr1(k) = r1_vals(k*10, 3);
    
    xr11(k) = xr1(k) + 0.1*cos(tr1(k));
    yr11(k) = yr1(k) + 0.1*sin(tr1(k));
    
    draw_graph(xr1, yr1);
    draw_robot(xr11, yr11, tr1); % Draw the robot and its path
    plot(xr1(k), yr1(k), '-k')
    
    drawnow
    
    % 2. Captura o quadro atual e grava no vídeo (DENTRO DO LOOP)
    frame = getframe(fig);
    writeVideo(v, frame);
    
    hold off
    k = k + 1; % increase the sampling counter
end

% 3. Fechar e salvar o arquivo de vídeo
clear cleanupObj; % Executa o close(v) aqui
disp('Vídeo salvo com sucesso: simulacao_2d.mp4');

%% === Nested Functions: Draw the mobile robot & Path ====
    function draw_graph(r1x, r1y)
        xmin = -2.0; xmax = 2.0;
        ymin = -2.0; ymax = 2.0;
        plot(ref_vals(:,1), ref_vals(:,2), '-', r1x, r1y, '--', 'LineWidth', 2)
        title('Trajectory Tracking')
        ylabel('Y (m)')
        xlabel('X (m)')
        axis([xmin xmax ymin ymax])
        axis square
        hold on
    end

    function draw_robot(x, y, theta)
        mob_L = 0.4; % Mobile Robot length
        mob_W = 0.3; % Mobile Robot width
        Tire_W = 0.02; % Tire width
        Tire_L = mob_L/2; % Tire length
        
        % Body
        v1 = [mob_L; -mob_W]; v2 = [-mob_L/4; -mob_W];
        v3 = [-mob_L/4; mob_W]; v4 = [mob_L; mob_W];
        
        % Right Tire
        v5 = [Tire_L/2; -mob_W-0.02]; v6 = [Tire_L/2; -mob_W-Tire_W-0.02];
        v7 = [-Tire_L/2; -mob_W-Tire_W-0.02]; v8 = [-Tire_L/2; -mob_W-0.02];
        
        % Left Tire
        v9 = [Tire_L/2; mob_W+0.02]; v10 = [Tire_L/2; mob_W+Tire_W+0.02];
        v11 = [-Tire_L/2; mob_W+Tire_W+0.02]; v12 = [-Tire_L/2; mob_W+0.02];
        
        % Line
        v13 = [0; -mob_W-0.02]; v14 = [0; mob_W+0.02];
        
        % Front Tire
        v15 = [mob_L; Tire_W/2]; v16 = [mob_L; -Tire_W/2];
        v17 = [mob_L-Tire_L/1.5; -Tire_W/2]; v18 = [mob_L-Tire_L/1.5; Tire_W/2];
        
        R = [cos(theta(k)) -sin(theta(k)); sin(theta(k)) cos(theta(k))]; % Rotation Matrix
        P = [x(k); y(k)]; % Position Matrix
        
        v1=R*v1+P; v2=R*v2+P; v3=R*v3+P; v4=R*v4+P;
        v5=R*v5+P; v6=R*v6+P; v7=R*v7+P; v8=R*v8+P;
        v9=R*v9+P; v10=R*v10+P; v11=R*v11+P; v12=R*v12+P;
        v13=R*v13+P; v14=R*v14+P;
        v15=R*v15+P; v16=R*v16+P; v17=R*v17+P; v18=R*v18+P;
        
        % Body
        mob_x = [v1(1) v2(1) v3(1) v4(1) v1(1)];
        mob_y = [v1(2) v2(2) v3(2) v4(2) v1(2)];
        plot(mob_x, mob_y, '-k', 'linewidth', 2)
        
        % Right Tire
        mob_x = [v5(1) v6(1) v7(1) v8(1) v5(1)];
        mob_y = [v5(2) v6(2) v7(2) v8(2) v5(2)];
        plot(mob_x, mob_y, '-k', 'linewidth', 2)
        fill(mob_x, mob_y, 'b')
        
        % Left Tire
        mob_x = [v9(1) v10(1) v11(1) v12(1) v9(1)];
        mob_y = [v9(2) v10(2) v11(2) v12(2) v9(2)];
        plot(mob_x, mob_y, '-k', 'linewidth', 2)
        fill(mob_x, mob_y, 'b')
        
        % Line Between tires
        mob_x = [v13(1) v14(1)];
        mob_y = [v13(2) v14(2)];
        plot(mob_x, mob_y, '-k', 'linewidth', 3)
        
        % Front tire
        mob_x = [v15(1) v16(1) v17(1) v18(1) v15(1)];
        mob_y = [v15(2) v16(2) v17(2) v18(2) v15(2)];
        plot(mob_x, mob_y, '-k', 'linewidth', 1)
        fill(mob_x, mob_y, 'b')
    end
end

%% === Funções auxiliares ===
function [ref, r1] = get_workspace_vars()
    if evalin('base', 'exist(''qref'', ''var'') && exist(''qrob'', ''var'')')
        ref = evalin('base', 'qref');
        r1  = evalin('base', 'qrob');
    elseif evalin('base', 'exist(''out'', ''var'')')
        out = evalin('base', 'out');
        ref = out.qref;
        r1  = out.qrob;
    else
        error(['Variáveis "qref" e "qrob" não encontradas no Workspace. ', ...
               'Carregue o arquivo .mat (load(''seu_arquivo.mat'')) antes de executar ', ...
               'ou chame: mobile_robot_LF_leader_video_2(qref, qrob)']);
    end
end

function vals = extract_values(data)
    if isstruct(data) && isfield(data, 'signals')
        vals = data.signals.values;
    elseif isa(data, 'timeseries')
        vals = data.Data;
    elseif isnumeric(data)
        vals = data;
    else
        error('Formato de variável não suportado. Esperado struct (.signals.values), timeseries ou matriz.');
    end
end