%% plot_fosmc_results.m
% Pos-processamento dos resultados do FOSMC (Simulink + MobileSim/ARIA).
% Os dados sao lidos de arquivos .mat com os sinais logados pelo modelo:
%   error, qref, qrob, vctr, vref, vrob, vrr, verr, ss, ssr, dss, dssr,
%   theta1, theta2, taxa1, taxa2
% Formatos aceitos por sinal: "Structure With Time" ou timeseries.

clear; clc; close all

%% Configuracao
data_files   = ["fosmc_mobilesim_fuzzy_data.mat"];
legend_items = {'FOSMC'};
assert(numel(data_files) == numel(legend_items), ...
    'data_files e legend_items devem ter o mesmo tamanho.');

set(groot, 'defaultTextInterpreter',         'latex');
set(groot, 'defaultAxesTickLabelInterpreter','latex');
set(groot, 'defaultLegendInterpreter',       'latex');
set(groot, 'defaultFigureWindowState',       'maximized');
set(groot, 'defaultAxesFontSize',   15);
set(groot, 'defaultTextFontSize',   15);
set(groot, 'defaultLegendFontSize', 15);

% Estilos para graficos "referencia x controlador" (a referencia e preta)
sty_trk.ls  = {'--', ':', '-.', '-'};
sty_trk.col = {[.4 .4 .4], [.55 .55 .55], [.7 .7 .7], [.25 .25 .25]};
% Estilos para graficos de um sinal por controlador
sty_sig.ls  = {'-', '--', ':', '-.'};
sty_sig.col = {[0 0 0], [.4 .4 .4], [.55 .55 .55], [.7 .7 .7]};

%% Carrega os dados
nF = numel(data_files);
D  = cell(1, nF);
for i = 1:nF
    if ~isfile(data_files(i))
        error('Arquivo nao encontrado: %s', data_files(i));
    end
    D{i} = load(data_files(i));
end

%% Metricas de erro
% norm = (1/N) * e'e  (erro quadratico medio)
for i = 1:nF
    [~, e] = get_sig(D{i}.error);
    N    = size(e, 1);
    nrm  = sum(e.^2, 1) / N;
    rmsv = sqrt(nrm);
    mx   = max(abs(e), [], 1);

    fprintf('\n             %s\n', legend_items{i});
    fprintf('         x           y          th\n');
    fprintf('norm  %10.3e  %10.3e  %10.3e\n', nrm);
    fprintf('rms   %10.3e  %10.3e  %10.3e\n', rmsv);
    fprintf('max   %10.3e  %10.3e  %10.3e\n', mx);
end
fprintf('\n');

%% Trajetorias (plano xy)
[t_qref, qref] = get_sig(D{1}.qref);
Tq = cell(1, nF);
Q  = cell(1, nF);
for i = 1:nF
    [Tq{i}, Q{i}] = get_sig(D{i}.qrob);
end

figure('Name', 'Trajetoria xy', 'NumberTitle', 'off');
hold on; box on
hh = plot(qref(:,1), qref(:,2), 'k-', 'LineWidth', 2);
for i = 1:nF
    c = pick(sty_trk.col, i);
    hh = [hh, plot(Q{i}(:,1), Q{i}(:,2), ...
        'LineStyle', pick(sty_trk.ls, i), 'Color', c, 'LineWidth', 2)]; %#ok<AGROW>
    % ponto inicial do robo
    plot(Q{i}(1,1), Q{i}(1,2), 'o', 'Color', c, 'MarkerFaceColor', c, ...
        'HandleVisibility', 'off');
end
ylabel('$y$ [m]')
xlabel('$x$ [m]')
axis square
axis([-2, 2, -2, 2])   % se o robo sair do quadro, aumente aqui
legend(hh, [{'reference'}, legend_items(:)'], ...
    'Interpreter', 'latex', 'Location', 'northeastoutside');

%% Rastreamento (x, y, theta no tempo)
trk_lab  = {'$x_\mathrm{r}$, $x$ ${\scriptstyle \mathrm{[m]}}$', ...
            '$y_\mathrm{r}$, $y$ ${\scriptstyle \mathrm{[m]}}$', ...
            '$\theta_\mathrm{r}$, $\theta$ ${\scriptstyle \mathrm{[rad]}}$'};
trk_name = {'Rastreamento x', 'Rastreamento y', 'Rastreamento theta'};

for k = 1:3
    figure('Name', trk_name{k}, 'NumberTitle', 'off');
    hold on; box on; grid on
    hh   = plot(t_qref, qref(:,k), 'k-', 'LineWidth', 2);
    allv = qref(:,k);
    tmax = t_qref(end);
    for i = 1:nF
        hh = [hh, plot(Tq{i}, Q{i}(:,k), ...
            'LineStyle', pick(sty_trk.ls, i), 'Color', pick(sty_trk.col, i), ...
            'LineWidth', 2)]; %#ok<AGROW>
        allv = [allv; Q{i}(:,k)]; %#ok<AGROW>
        tmax = max(tmax, Tq{i}(end));
    end
    ylabel(trk_lab{k})
    xlabel('time [s]')
    xlim([0, tmax])
    if k < 3
        ylim([-2, 2])
    else
        % theta e desenrolado: limites ajustados aos dados
        pad = 0.1 * max(max(allv) - min(allv), 1);
        ylim([min(allv) - pad, max(allv) + pad])
    end
    legend(hh, [{'reference'}, legend_items(:)'], ...
        'Interpreter', 'latex', 'Location', 'northeast');
end

%% Funcoes de selecao de coluna / norma usadas nas especificacoes abaixo
col = @(k) @(v) v(:, k);
xyn = @(v) hypot(v(:,1), v(:,2));
K = [0 0 0];
G = [.5 .5 .5];
% mk(ylabel, ylim, curves): curves = {campo, funcao, rotulo, cor, compartilhada}
%   rotulo vazio -> usa o nome do controlador
%   cor vazia    -> usa o estilo do controlador
%   compartilhada=true -> curva plotada so uma vez (ex.: referencia)
% ylim = [] -> escala automatica
mk = @(lab, lim, cur) struct('ylabel', lab, 'ylim', lim, 'curves', {cur});

%% Erros de postura
plot_stack(D, legend_items, [ ...
    mk('$xy_\mathrm{e}$ ${\scriptstyle \mathrm{[m]}}$',     [0 1],  {'error', xyn,    '', [], false}), ...
    mk('$\theta_\mathrm{e}$ ${\scriptstyle \mathrm{[rad]}}$', [-1 1], {'error', col(3), '', [], false}) ], ...
    sty_sig, 'Erros de postura');

%% Velocidades de controle
plot_stack(D, legend_items, [ ...
    mk('$v_\mathrm{c_1}$ ${\scriptstyle \mathrm{[m/s]}}$',   [-1 1], {'vctr', col(1), '', [], false}), ...
    mk('$v_\mathrm{c_2}$ ${\scriptstyle \mathrm{[rad/s]}}$', [-2 2], {'vctr', col(2), '', [], false}) ], ...
    sty_sig, 'Velocidades de controle');

%% Velocidades (referencia x robo)
plot_stack(D, legend_items, [ ...
    mk('$v_\mathrm{r}$, $v$ ${\scriptstyle \mathrm{[m/s]}}$', [-1 1], ...
       {'vrob', col(1), '$v$',             G, false; ...
        'vref', col(1), '$v_\mathrm{r}$',  K, true}), ...
    mk('$\omega_\mathrm{r}$, $\omega$ ${\scriptstyle \mathrm{[rad/s]}}$', [-2 2], ...
       {'vrob', col(2), '$\omega$',            G, false; ...
        'vref', col(2), '$\omega_\mathrm{r}$', K, true}) ], ...
    sty_sig, 'Velocidades');

%% Erros de velocidade
plot_stack(D, legend_items, [ ...
    mk('$v_\mathrm{e_1}$, $v_\mathrm{c_1}^*$', [-1 1], ...
       {'vrr',  col(1), '$v_\mathrm{c_1}^*$', G, false; ...
        'verr', col(1), '$v_\mathrm{e_1}$',   K, false}), ...
    mk('$v_\mathrm{e_2}$, $v_\mathrm{c_2}^*$', [-1 1], ...
       {'vrr',  col(2), '$v_\mathrm{c_2}^*$', G, false; ...
        'verr', col(2), '$v_\mathrm{e_2}$',   K, false}) ], ...
    sty_sig, 'Erros de velocidade');

%% Superficies de deslizamento
plot_stack(D, legend_items, [ ...
    mk('$\sigma_1$',   [-2 2], {'ss',  col(1), '', [], false}), ...
    mk('$\sigma^*_1$', [-2 2], {'ssr', col(1), '', [], false}) ], ...
    sty_sig, 'Superficie 1');

plot_stack(D, legend_items, [ ...
    mk('$\sigma_2$',   [-10 10], {'ss',  col(2), '', [], false}), ...
    mk('$\sigma^*_2$', [-10 10], {'ssr', col(2), '', [], false}) ], ...
    sty_sig, 'Superficie 2');

%% Derivadas das superficies
% Os limites fixos abaixo cortam o sinal se ele passar deles; use [] para auto.
plot_stack(D, legend_items, [ ...
    mk('$\dot\sigma_1$',   [-10 10], {'dss',  col(1), '', [], false}), ...
    mk('$\dot\sigma^*_1$', [-30 30], {'dssr', col(1), '', [], false}) ], ...
    sty_sig, 'Derivada superficie 1');

plot_stack(D, legend_items, [ ...
    mk('$\dot\sigma_2$',   [-30 30],   {'dss',  col(2), '', [], false}), ...
    mk('$\dot\sigma^*_2$', [-150 150], {'dssr', col(2), '', [], false}) ], ...
    sty_sig, 'Derivada superficie 2');

%% Parametros adaptativos (theta1, theta2) e taxas (taxa1, taxa2)
campos   = {'theta1', 'theta2', 'taxa1', 'taxa2'};
nomes    = {'Parametros adaptativos theta1', 'Parametros adaptativos theta2', ...
            'Taxa adaptativa theta1',        'Taxa adaptativa theta2'};
ylabs    = {'$\theta_1$', '$\theta_2$', '$\dot\theta_1$', '$\dot\theta_2$'};
% Prefixos da legenda. Sao concatenados (e nao passados a sprintf), entao
% o "\" nao e interpretado como escape (\t virava TAB e gerava "$heta").
prefixos = {'\theta_{1,', '\theta_{2,', '\dot\theta_{1,', '\dot\theta_{2,'};
cores    = lines(8);
estilos  = {'-', '--', ':', '-.', '-', '--', ':', '-.'};

for c = 1:numel(campos)
    for i = 1:nF
        if ~isfield(D{i}, campos{c})
            warning('Campo "%s" ausente em "%s": figura ignorada.', campos{c}, legend_items{i});
            continue
        end
        [t, y] = get_sig(D{i}.(campos{c}));
        n_elem = size(y, 2);

        figure('Name', sprintf('%s - %s', nomes{c}, legend_items{i}), 'NumberTitle', 'off');
        hold on; box on; grid on
        h   = gobjects(1, n_elem);
        leg = cell(1, n_elem);
        for k = 1:n_elem
            j = mod(k-1, 8) + 1;
            h(k) = plot(t, y(:,k), 'Color', cores(j,:), ...
                'LineStyle', estilos{j}, 'LineWidth', 1.2);
            leg{k} = ['$' prefixos{c} num2str(k) '}$'];
        end
        ylabel(ylabs{c}, 'Interpreter', 'latex');
        xlabel('time [s]');
        xlim([0, max(t)]);
        legend(h, leg, 'Interpreter', 'latex', 'Location', 'eastoutside', 'FontSize', 9);
    end
end

%% ===================== Funcoes auxiliares =====================
function v = pick(list, i)
    % Seleciona o i-esimo item de uma lista, repetindo ciclicamente.
    v = list{mod(i-1, numel(list)) + 1};
end

function [t, vals] = get_sig(s)
    % Retorna tempo (N x 1) e valores (N x canais) de um sinal logado.
    if isa(s, 'timeseries')
        t = s.Time(:);
        vals = squeeze(s.Data);
    elseif isstruct(s) && isfield(s, 'signals')       % Structure With Time
        t = s.time(:);
        vals = squeeze(s.signals(1).values);
    elseif isstruct(s) && isfield(s, 'values')        % struct com time/values
        t = s.time(:);
        vals = squeeze(s.values);
    else
        error('Formato de sinal nao reconhecido.');
    end
    if isvector(vals)
        vals = vals(:);
    elseif size(vals,1) ~= numel(t) && size(vals,2) == numel(t)
        vals = vals.';
    end
end

function plot_stack(D, items, spec, sty, fig_name)
    % Uma figura com um subplot por elemento de "spec".
    nF = numel(D);
    nS = numel(spec);
    figure('Name', fig_name, 'NumberTitle', 'off');
    for s = 1:nS
        ax = subplot(nS, 1, s);
        hold(ax, 'on'); box(ax, 'on'); grid(ax, 'on');
        cur  = spec(s).curves;
        hh   = [];
        lab  = {};
        tmax = 0;
        for c = 1:size(cur, 1)
            field = cur{c, 1};
            if cur{c, 5}, idx = 1; else, idx = 1:nF; end
            for i = idx
                if ~isfield(D{i}, field)
                    warning('Campo "%s" ausente em "%s": curva ignorada.', field, items{i});
                    continue
                end
                [t, v] = get_sig(D{i}.(field));
                y = cur{c, 2}(v);
                if isempty(cur{c, 4}), clr = pick(sty.col, i); else, clr = cur{c, 4}; end
                hh = [hh, plot(ax, t, y, 'LineStyle', pick(sty.ls, i), ...
                    'Color', clr, 'LineWidth', 2)]; %#ok<AGROW>
                if isempty(cur{c, 3})
                    L = items{i};
                elseif nF > 1 && ~cur{c, 5}
                    L = sprintf('%s (%s)', cur{c, 3}, items{i});
                else
                    L = cur{c, 3};
                end
                lab{end+1} = L; %#ok<AGROW>
                tmax = max(tmax, t(end));
            end
        end
        ylabel(ax, spec(s).ylabel);
        if ~isempty(spec(s).ylim), ylim(ax, spec(s).ylim); end
        if tmax > 0, xlim(ax, [0, tmax]); end
        if s == nS, xlabel(ax, 'time [s]'); end
        if ~isempty(hh)
            legend(ax, hh, lab, 'Interpreter', 'latex', 'Location', 'northeast');
        end
    end
end