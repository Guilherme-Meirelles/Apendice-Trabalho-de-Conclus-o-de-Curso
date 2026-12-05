clc
close all
clear all

%%
data_files = ["fosmc_ideal_fuzzy_data.mat"]
legend_itens = {'FOSMC'}; 
line_types = ["-","--"];
line_fade = 0.4;

%%
set(groot,'defaultTextInterpreter','latex');
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaultLegendInterpreter','latex');
set(groot,'defaultFigureWindowState','maximized');
set(groot,'defaultAxesFontSize',15);
set(groot,'defaultTextFontSize',15);
set(groot,'defaultLegendFontSize',15);

for i = 1:length(data_files)
    data{i} = load(data_files(i));

    norm_x=(data{i}.error.signals(1).values(:,1)'*data{i}.error.signals(1).values(:,1))/length(data{i}.error.signals(1).values(:,1));
    norm_y=(data{i}.error.signals(1).values(:,2)'*data{i}.error.signals(1).values(:,2))/length(data{i}.error.signals(1).values(:,2));
    norm_o=(data{i}.error.signals(1).values(:,3)'*data{i}.error.signals(1).values(:,3))/length(data{i}.error.signals(1).values(:,3));

    divX = size(data{i}.error.signals.values(:,1));
    divY = size(data{i}.error.signals.values(:,2));
    divTh = size(data{i}.error.signals.values(:,3));
    rmsX = sqrt(sum(data{i}.error.signals.values(:,1).^2)/divX(1));
    rmsY = sqrt(sum(data{i}.error.signals.values(:,2).^2)/divY(1));
    rmsTh = sqrt(sum(data{i}.error.signals.values(:,3).^2)/divTh(1));
    rms = [rmsX; rmsY; rmsTh];
    maxX = max(abs(data{i}.error.signals.values(:,1)));
    maxY = max(abs(data{i}.error.signals.values(:,2)));
    maxTh = max(abs(data{i}.error.signals.values(:,3)));
    maxx = [maxX; maxY; maxTh];

disp('             ' + strtok(data_files(i),'_'))
disp('         x         y        th')
disp(['norm ', num2str(norm_x,'%10.3e\n'), '  ', num2str(norm_y,'%10.3e\n'), '  ',num2str(norm_o,'%10.3e\n')])
disp(['rms  ', num2str(rms(1),'%10.3e\n'), '  ', num2str(rms(2),'%10.3e\n'), '  ',num2str(rms(3),'%10.3e\n')])
disp(['max  ', num2str(maxx(1),'%10.3e\n'), '  ', num2str(maxx(2),'%10.3e\n'), '  ',num2str(maxx(3),'%10.3e\n')])
disp(' ')
end

%% trajectories
figure();
hold on
plot(data{1}.qref.signals.values(:,1),data{1}.qref.signals.values(:,2), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',2);
for i = 1:length(data_files)
    plot(data{i}.qrob.signals.values(:,1),data{i}.qrob.signals.values(:,2), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',2,'Color',[0 0 0]+line_fade*i);
end
ylabel('$y$ [m]')
xlabel('$x$ [m]')
axis square
axis([-2,2, -2, 2])
box on
h = legend([{'reference'}, legend_itens(:)']);
set(h,'Position', [0.8 0.75 0.1 0.1])

%% trakings
figure();
%sp1 = plot(2,2,1);
hold on
box on
plot(data{1}.qref.time, data{1}.qref.signals.values(:,1), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',2);
for i = 1:length(data_files)
    plot(data{i}.qref.time,data{i}.qrob.signals.values(:,1), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',2,'Color',[0 0 0]+line_fade*i);
end
ylabel('$x_\mathrm{r}$, $x$ ${\scriptstyle \mathrm{[m]}}$')
axis([0,50, -2, 2])
h = legend([{'reference'}, legend_itens(:)']);
set(h,'Position', [0.7 0.7 0.1 0.1])

figure();
%sp2 = subplot(2,2,3);
hold on
box on
plot(data{1}.qref.time, data{1}.qref.signals.values(:,2), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',2);
for i = 1:length(data_files)
    plot(data{i}.qref.time,data{i}.qrob.signals.values(:,2), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',2,'Color',[0 0 0]+line_fade*i);
end
ylabel('$y_\mathrm{r}$, $y$ ${\scriptstyle \mathrm{[m]}}$')
xlabel('time [s]')
axis([0,50, -2, 2])

figure();
%sp3 = plot(2,2,4);
hold on
box on
plot(data{1}.qref.time, data{1}.qref.signals.values(:,3), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',2);
for i = 1:length(data_files)
    plot(data{i}.qref.time,data{i}.qrob.signals.values(:,3), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',2,'Color',[0 0 0]+line_fade*i);
end
ylabel('$\theta_\mathrm{r}$, $\theta$ ${\scriptstyle \mathrm{[rad]}}$')
xlabel('time [s]')
axis([0,50, -1, 7])

%% posture errors
figure()
for i = 1:length(data_files)
    err{i} = sqrt(data{i}.error.signals.values(:,1).^2 + data{i}.error.signals.values(:,2).^2);
end

for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1) 
    sp1 = subplot(2,1,1);
    hold on 
    box on
    plot(data{i}.error.time, err{i}, 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$xy_\mathrm{e}$, ${\scriptstyle \mathrm{[m]}}$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -1, 1])
    legenda([0.7 0.7 0.23 0.23], legend_itens(i), {'none'})
    
    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2, 1, 2);
    hold on 
    box on
    plot(data{i}.error.time, data{i}.error.signals.values(:,3), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\theta_\mathrm{e}$ ${\scriptstyle \mathrm{[rad]}}$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -1, 1])
    legenda([0.7 0.7 0.23 0.23], legend_itens(i), {'none'})
end

%% control velocities
figure();
for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1);
    sp1 = subplot(2, 1, 1);
    hold on 
    box on
    plot(data{i}.vctr.time, data{i}.vctr.signals.values(:,1), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$v_\mathrm{c_1}$ ${\scriptstyle \mathrm{[m/s]}}$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -1, 1])
    legenda([0.7 0.07 0.23 0.23], legend_itens(i), {'none'})
    
    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2,1,2);
    hold on 
    box on
    plot(data{i}.vctr.time, data{i}.vctr.signals.values(:,2), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$v_\mathrm{c_2}$ ${\scriptstyle \mathrm{[rad/s]}}$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
    legenda([0.7 0.7 0.23 0.23], legend_itens(i), {'none'})
end

%% velocities
figure();
for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1);
    sp1 = subplot(2, 1, 1);
    hold on 
    box on
    plot(data{i}.vrob.time,data{i}.vrob.signals.values(:,1), '-', 'LineWidth',2,'Color',[0 0 0]+0.5);
    plot(data{1}.vref.time, data{1}.vref.signals.values(:,1), '-', 'LineWidth',2,'Color',[0 0 0]);
    set(gca, 'YGrid', 'on');
    ylabel({'$v_\mathrm{r}$, $v$'; '${\scriptstyle \mathrm{[m/s]}}$'})
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -1, 1])
    legenda([0.83 0.03 0.16 0.34], {'$v_\mathrm{r}$', '$v$'}, {[0 0 0],[0 0 0]+0.5})
    legenda([0.1 0.07 0.22 0.23], legend_itens(i), {'none'})
    
    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2, 1, 2);
    hold on 
    box on
    plot(data{i}.vrob.time,data{i}.vrob.signals.values(:,2), '-', 'LineWidth',2,'Color',[0 0 0]+0.5);
    plot(data{1}.vref.time, data{1}.vref.signals.values(:,2), '-', 'LineWidth',2,'Color',[0 0 0]);
    set(gca, 'YGrid', 'on');
    ylabel({'$\omega_\mathrm{r}$, $\omega$','${\scriptstyle \mathrm{[rad/s]}}$'})
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
    legenda([0.83 0.63 0.16 0.34], {'$\omega_\mathrm{r}$', '$\omega$'}, {[0 0 0],[0 0 0]+0.5})
    legenda([0.1 0.07 0.22 0.23], legend_itens(i), {'none'})
end

%% velocity errors
figure();
for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1);
    sp1 = subplot(2, 1, 1);
    hold on 
    box on
    plot(data{i}.vrr.time, data{i}.vrr.signals.values(:,1), '-', 'LineWidth',2,'Color',[0 0 0]+0.5);
    plot(data{i}.verr.time, data{i}.verr.signals.values(:,1), '-', 'LineWidth',2,'Color',[0 0 0]);
    ylabel('$v_\mathrm{e_1}$, $v_\mathrm{c_1}^*$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -1, 1])
    legenda([0.83 0.63 0.16 0.34], {'$v_\mathrm{e_1}$', '$v_\mathrm{c_1}^*$'}, {[0 0 0],[0 0 0]+0.5})
    legenda([0.1 0.7 0.22 0.23], legend_itens(i), {'none'})
    
    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2, 1, 2);
    hold on 
    box on
    plot(data{i}.vrr.time, data{i}.vrr.signals.values(:,2), '-', 'LineWidth',2,'Color',[0 0 0]+0.5);
    plot(data{i}.verr.time, data{i}.verr.signals.values(:,2), '-', 'LineWidth',2,'Color',[0 0 0]);
    ylabel('$v_\mathrm{e_2}$, $v_\mathrm{c_2}^*$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -1, 1])
    legenda([0.83 0.63 0.16 0.34], {'$v_\mathrm{e_2}$', '$v_\mathrm{c_2}^*$'}, {[0 0 0],[0 0 0]+0.5})
    legenda([0.1 0.7 0.22 0.23], legend_itens(i), {'none'})
end

%% surfaces 1
figure();
for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1);
    sp1 = subplot(2, 1, 1);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.ss.signals.values(:,1), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\sigma_1$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
    legenda([0.76 0.7 0.22 0.23], legend_itens(i), {'none'})
    
    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2, 1, 2);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.ssr.signals.values(:,1), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\sigma^*_1$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
    legenda([0.76 0.7 0.22 0.23], legend_itens(i), {'none'})
end
 
%% surfaces 2
figure();
for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1);
    sp1 = subplot(2, 1, 1);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.ss.signals.values(:,2), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\sigma_2$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -10, 10])
    legenda([0.76 0.7 0.22 0.23], legend_itens(i), {'none'})

    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2, 1, 2);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.ssr.signals.values(:,2), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\sigma^*_2$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -10, 10])
    legenda([0.76 0.1 0.22 0.23], legend_itens(i), {'none'})
end

%% surfaces derivative 1
figure();
for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1);
    sp1 = subplot(2, 1, 1);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.dss.signals.values(:,1), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\dot\sigma_1$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -10, 10])
    legenda([0.76 0.7 0.22 0.23], legend_itens(i), {'none'})
    
    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2, 1, 2);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.dssr.signals.values(:,1), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\dot\sigma^*_1$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -30, 30])
    legenda([0.76 0.02 0.22 0.23], legend_itens(i), {'none'})
end

%% surfaces derivative 2
figure();
for i = 1:length(data_files)
    %sp1 = subplot(4,2,i*2-1);
    sp1 = subplot(2, 1, 1);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.dss.signals.values(:,2), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\dot\sigma_2$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -30, 30])
    legenda([0.76 0.7 0.22 0.23], legend_itens(i), {'none'})

    %sp2 = subplot(4,2,i*2);
    sp2 = subplot(2, 1, 2);
    hold on 
    box on
    plot(data{i}.qrob.time, data{i}.dssr.signals.values(:,2), 'k-', 'LineWidth',2);
    set(gca, 'YGrid', 'on');
    ylabel('$\dot\sigma^*_2$')
    if i == 4
        xlabel('time [s]')
    end
    axis([0,50, -150, 150])
    legenda([0.76 0.7 0.22 0.23], legend_itens(i), {'none'})
    %ajustaFontesEscalaveis(14);
end

%% theta1
figure('Name', 'Parâmetros Adaptativos \theta_1', 'NumberTitle', 'off');

% Paleta de 8 cores e estilos de linha distintos para diferenciação visual
cores   = lines(8); 
estilos = {'-', '--', ':', '-.', '-', '--', ':', '-.'};

for i = 1:length(data)
    % Subplot para separar as simulações se length(data) > 1
    %subplot(length(data), 1, i);
    hold on; box on;
    
    t = data{i}.theta1.time;
    y = squeeze(data{i}.theta1.signals.values);
    
    % Garante que a matriz esteja no formato (Amostras x 8)
    if size(y, 1) ~= length(t)
        y = y';
    end
    
    % Plot dos 8 elementos com cores e estilos diferentes
    h = zeros(1, 8);
    for elem = 1:8
        h(elem) = plot(t, y(:, elem), ...
            'Color', cores(elem, :), ...
            'LineStyle', estilos{elem}, ...
            'LineWidth', 1.0);
    end
    
    set(gca, 'YGrid', 'on', 'XGrid', 'on');
    ylabel('$\theta_1$', 'Interpreter', 'latex');
    
    if i == length(data)
        xlabel('time [s]');
    end
    
    % 1. Redimensionamento Automático dos Eixos
    xlim([0, max(t)]);
    ylim('auto'); % Permite ao MATLAB ajustar o limite vertical conforme o min/max dos dados
    
    % 2. Legenda para cada um dos 8 elementos (\theta_{1,1} até \theta_{1,8})
    leg_itens = arrayfun(@(k) sprintf('$\\theta_{1,%d}$', k-1), 1:8, 'UniformOutput', false);
    legend(h, leg_itens, 'Interpreter', 'latex', 'Location', 'eastoutside', 'FontSize', 14);
end

%% theta2
figure('Name', 'Parâmetros Adaptativos \theta_1', 'NumberTitle', 'off');

% Paleta de 8 cores e estilos de linha distintos para diferenciação visual
cores   = lines(8); 
estilos = {'-', '--', ':', '-.', '-', '--', ':', '-.'};

for i = 1:length(data)
    % Subplot para separar as simulações se length(data) > 1
    %subplot(length(data), 1, i);
    hold on; box on;
    
    t = data{i}.theta2.time;
    y = squeeze(data{i}.theta2.signals.values);
    
    % Garante que a matriz esteja no formato (Amostras x 8)
    if size(y, 1) ~= length(t)
        y = y';
    end
    
    % Plot dos 8 elementos com cores e estilos diferentes
    h = zeros(1, 8);
    for elem = 1:8
        h(elem) = plot(t, y(:, elem), ...
            'Color', cores(elem, :), ...
            'LineStyle', estilos{elem}, ...
            'LineWidth', 1.0);
    end
    
    set(gca, 'YGrid', 'on', 'XGrid', 'on');
    ylabel('$\theta_2$', 'Interpreter', 'latex');
    
    if i == length(data)
        xlabel('time [s]');
    end
    
    % 1. Redimensionamento Automático dos Eixos
    xlim([0, max(t)]);
    ylim('auto'); % Permite ao MATLAB ajustar o limite vertical conforme o min/max dos dados
    
    % 2. Legenda para cada um dos 8 elementos (\theta_{1,1} até \theta_{1,8})
    leg_itens = arrayfun(@(k) sprintf('$\\theta_{2,%d}$', k-1), 1:8, 'UniformOutput', false);
    legend(h, leg_itens, 'Interpreter', 'latex', 'Location', 'eastoutside', 'FontSize', 14);
end

%%taxa1
figure('Name', 'Parâmetros Adaptativos \taxa_1', 'NumberTitle', 'off');

% Paleta de 8 cores e estilos de linha distintos para diferenciação visual
cores   = lines(8); 
estilos = {'-', '--', ':', '-.', '-', '--', ':', '-.'};

for i = 1:length(data)
    % Subplot para separar as simulações se length(data) > 1
    %subplot(length(data), 1, i);
    hold on; box on;
    
    t = data{i}.taxa1.time;
    y = squeeze(data{i}.taxa1.signals.values);
    
    % Garante que a matriz esteja no formato (Amostras x 8)
    if size(y, 1) ~= length(t)
        y = y';
    end
    
    % Plot dos 8 elementos com cores e estilos diferentes
    h = zeros(1, 8);
    for elem = 1:8
        h(elem) = plot(t, y(:, elem), ...
            'Color', cores(elem, :), ...
            'LineStyle', estilos{elem}, ...
            'LineWidth', 1.0);
    end
    
    set(gca, 'YGrid', 'on', 'XGrid', 'on');
    ylabel('$\dot\theta_1$', 'Interpreter', 'latex');
    
    if i == length(data)
        xlabel('time [s]');
    end
    
    % 1. Redimensionamento Automático dos Eixos
    xlim([0, max(t)]);
    ylim('auto'); % Permite ao MATLAB ajustar o limite vertical conforme o min/max dos dados
    
    % 2. Legenda para cada um dos 8 elementos (\theta_{1,1} até \theta_{1,8})
    leg_itens = arrayfun(@(k) sprintf('$\\dot\\theta_{1,%d}$', k-1), 1:8, 'UniformOutput', false);
    legend(h, leg_itens, 'Interpreter', 'latex', 'Location', 'eastoutside', 'FontSize', 8);
end
%%

%%taxa2
figure('Name', 'Parâmetros Adaptativos \taxa_1', 'NumberTitle', 'off');

% Paleta de 8 cores e estilos de linha distintos para diferenciação visual
cores   = lines(8); 
estilos = {'-', '--', ':', '-.', '-', '--', ':', '-.'};

for i = 1:length(data)
    % Subplot para separar as simulações se length(data) > 1
    %subplot(length(data), 1, i);
    hold on; box on;
    
    t = data{i}.taxa2.time;
    y = squeeze(data{i}.taxa2.signals.values);
    
    % Garante que a matriz esteja no formato (Amostras x 8)
    if size(y, 1) ~= length(t)
        y = y';
    end
    
    % Plot dos 8 elementos com cores e estilos diferentes
    h = zeros(1, 8);
    for elem = 1:8
        h(elem) = plot(t, y(:, elem), ...
            'Color', cores(elem, :), ...
            'LineStyle', estilos{elem}, ...
            'LineWidth', 1.0);
    end
    
    set(gca, 'YGrid', 'on', 'XGrid', 'on');
    ylabel('$\dot\theta_2$', 'Interpreter', 'latex');
    
    if i == length(data)
        xlabel('time [s]');
    end
    
    % 1. Redimensionamento Automático dos Eixos
    xlim([0, max(t)]);
    ylim('auto'); % Permite ao MATLAB ajustar o limite vertical conforme o min/max dos dados
    
    % 2. Legenda para cada um dos 8 elementos (\theta_{1,1} até \theta_{1,8})
    leg_itens = arrayfun(@(k) sprintf('$\\dot\\theta_{2,%d}$', k-1), 1:8, 'UniformOutput', false);
    legend(h, leg_itens, 'Interpreter', 'latex', 'Location', 'eastoutside', 'FontSize', 8);
end
%%
%%


function legenda(pos, itens, colors)
    xl = xlim;
    yl = ylim;
    xs = xl(2) - xl(1);
    ys = yl(2) - yl(1);

    px = xl(1) + xs*pos(1);
    py = yl(1) + ys*pos(2);

    ln = px + xs*pos(3);
    wd = py + ys*pos(4);

    for i = 1:length(itens)
        if sum(strcmp([colors{:}],'none')) ~= length(itens)
            tx = px + xs*0.1;
            ty = py + ys*0.1 + (i-1)*ys*0.15;
            line([px+xs*0.02 tx-xs*0.02],[ty ty], 'LineStyle', '-', 'LineWidth',2, 'Color', colors{i})
        else
            tx = px + xs*0.01;
            ty = py + ys*0.1 + (i-1)*ys*0.15;
        end

        text(tx, ty, itens{i}, 'Color', 'k');
        line([px ln],[py py], 'Color', 'k')
        line([px px],[py wd], 'Color', 'k')
        line([px ln],[wd wd], 'Color', 'k')
        line([ln ln],[py wd], 'Color', 'k')
    end
end

function ajustaFontesEscalaveis(fontSizePt)
    figs = findall(0,'Type','figure');
    for f = 1:length(figs)
        % eixos (ticks, xlabel, ylabel)
        axs = findall(figs(f), 'Type', 'axes');
        for a = 1:length(axs)
            set(axs(a), 'FontSize', fontSizePt);      % define em pontos primeiro
            set(axs(a), 'FontUnits', 'normalized');    % depois converte p/ normalizado
        end
        % textos soltos (ex: sua função legenda())
        txts = findall(figs(f), 'Type', 'text');
        for t = 1:length(txts)
            set(txts(t), 'FontSize', fontSizePt);
            set(txts(t), 'FontUnits', 'normalized');
        end
        % legend() nativas (h = legend(...))
        legs = findall(figs(f), 'Type', 'legend');
        for l = 1:length(legs)
            set(legs(l), 'FontSize', fontSizePt);
            set(legs(l), 'FontUnits', 'normalized');
        end
    end
end