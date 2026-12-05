clc
close all
clear all

%%
data_files = ["backstepping_ideal_data.mat"];
legend_itens = ['CCC'];
line_types = ["-", "--", ":", "-.", "--."]; 
line_fade = 0.5;

%%
set(groot,'DefaultTextInterpreter','latex');
set(groot,'defaultAxesTickLabelInterpreter','latex'); 
set(groot,'defaultLegendInterpreter','latex');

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
disp(['norm ', num2str(norm_x,'%10.2e\n'), '  ', num2str(norm_y,'%10.2e\n'), '  ',num2str(norm_o,'%10.2e\n')])
disp(['rms  ', num2str(rms(1),'%10.2e\n'), '  ', num2str(rms(2),'%10.2e\n'), '  ',num2str(rms(3),'%10.2e\n')])
disp(['max  ', num2str(maxx(1),'%10.2e\n'), '  ', num2str(maxx(2),'%10.2e\n'), '  ',num2str(maxx(3),'%10.2e\n')])
disp(' ')
end

%% trajectories
figure();
hold on
plot(data{1}.qref.signals.values(:,1),data{1}.qref.signals.values(:,2), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',1);
for i = 1:length(data_files)
    plot(data{i}.qrob.signals.values(:,1),data{i}.qrob.signals.values(:,2), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',1,'Color',[0 0 0]+line_fade*i);
end
ylabel('$y$ [m]');
xlabel('$x$ [m]');
axis square
axis([-2,2, -2, 2]);
box on
legend([{'reference'}, legend_itens(:)']);


%% trakings
figure();
sp1 = subplot(2,2,1);
hold on
box on
plot(data{1}.qref.time, data{1}.qref.signals.values(:,1), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',1);
for i = 1:length(data_files)
    plot(data{i}.qref.time,data{i}.qrob.signals.values(:,1), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',1,'Color',[0 0 0]+line_fade*i);
end
ylabel('$x_\mathrm{r}$, $x$ ${\scriptstyle \mathrm{[m]}}$')
axis([0,50, -2, 2])

h=legend([{'reference'}, legend_itens(:)']);
set(h,'Position', [0.7 0.7 0.1 0.1])

sp2 = subplot(2,2,3);
hold on
box on
plot(data{1}.qref.time, data{1}.qref.signals.values(:,2), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',1);
for i = 1:length(data_files)
    plot(data{i}.qref.time,data{i}.qrob.signals.values(:,2), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',1,'Color',[0 0 0]+line_fade*i);
end
ylabel('$y_\mathrm{r}$, $y$ ${\scriptstyle \mathrm{[m]}}$')
xlabel('time [s]')
axis([0,50, -2, 2])

sp3 = subplot(2,2,4);
hold on
box on
plot(data{1}.qref.time, data{1}.qref.signals.values(:,3), "k-",'MarkerIndices',1:100:length(data{1}.qref.signals.values(:,2)),'LineWidth',1);
for i = 1:length(data_files)
    plot(data{i}.qref.time,data{i}.qrob.signals.values(:,3), line_types(i+1),'MarkerIndices',1:100:length(data{i}.qrob.signals.values(:,2)),'LineWidth',1,'Color',[0 0 0]+line_fade*i);
end
ylabel('$\theta_\mathrm{r}$, $\theta$ ${\scriptstyle \mathrm{[rad]}}$')
xlabel('time [s]')
axis([0,50, -1, 7])

%% posture errors
figure();
for i = 1:length(data)
    err{i} = sqrt(data{i}.error.signals.values(:,1).^2 + data{i}.error.signals.values(:,2).^2);
end

for i = 1:length(data)
    sp1 = subplot(length(data),2,i*2-1);
    hold on 
    box on
    plot(data{i}.error.time, err{i}, 'k-', 'LineWidth', 1);
    set(gca, 'YGrid', 'on');
    ylabel('$xy_\mathrm{e}$ ${\scriptstyle \mathrm{[m]}}$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -1, 2])
    
    sp2 = subplot(length(data),2,i*2);
    hold on 
    box on
    plot(data{i}.error.time, data{i}.error.signals.values(:,3), 'k-', 'LineWidth', 1);
    set(gca, 'YGrid', 'on');
    ylabel('$\theta_\mathrm{e}$ ${\scriptstyle \mathrm{[rad]}}$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -1, 1]) 
end


%% control velocities
figure();

for i = 1:length(data)
    sp1 = subplot(length(data),2,i*2-1);
    hold on 
    box on
    plot(data{i}.vctr.time, data{i}.vctr.signals.values(:,1), 'k-', 'LineWidth', 1);
    set(gca, 'YGrid', 'on');
    ylabel('$v_\mathrm{c_1}$ ${\scriptstyle \mathrm{[m/s]}}$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -1, 2])
    
    sp2 = subplot(length(data),2,i*2);
    hold on 
    box on
    plot(data{i}.vctr.time, data{i}.vctr.signals.values(:,2), 'k-', 'LineWidth', 1);
    set(gca, 'YGrid', 'on');
    ylabel('$v_\mathrm{c_2}$ ${\scriptstyle \mathrm{[rad/s]}}$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
end


%% velocities
figure();
for i = 1:length(data)
    sp1 = subplot(length(data),2,i*2-1);
    hold on 
    box on
    plot(data{1}.vref.time, data{1}.vref.signals.values(:,1), '-', 'LineWidth', 1,'Color',[0 0 0]);
    plot(data{i}.vrob.time,data{i}.vrob.signals.values(:,1), '-', 'LineWidth', 1,'Color',[0 0 0]+0.5);
    set(gca, 'YGrid', 'on');
    ylabel('$v_\mathrm{r}$, $v$ ${\scriptstyle \mathrm{[m/s]}}$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -0.5, 1])
    legenda([0.8 0.64 0.16 0.34], {'$v_\mathrm{r}$', '$v$'}, {[0 0 0],[0 0 0]+0.5})
    
    sp2 = subplot(length(data),2,i*2);
    hold on 
    box on
    plot(data{1}.vref.time, data{1}.vref.signals.values(:,2), '-', 'LineWidth', 1,'Color',[0 0 0]);
    plot(data{i}.vrob.time,data{i}.vrob.signals.values(:,2), '-', 'LineWidth', 1,'Color',[0 0 0]+0.5);
    set(gca, 'YGrid', 'on');
    ylabel('$\omega_\mathrm{r}$, $\omega$ ${\scriptstyle \mathrm{[rad/s]}}$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
    legenda([0.81 0.59 0.16 0.34], {'$\omega_\mathrm{r}$', '$\omega$'}, {[0 0 0],[0 0 0]+0.5})
end

%% velocity errors
figure();
for i = 1:length(data)
    sp1 = subplot(length(data),2,i*2-1);
    hold on 
    box on
    plot(data{i}.verr.time, data{i}.verr.signals.values(:,1), '-', 'LineWidth', 1,'Color',[0 0 0]);
    plot(data{i}.vrr.time, data{i}.vrr.signals.values(:,1), '-', 'LineWidth', 1,'Color',[0 0 0]+0.5);
    ylabel('$v_\mathrm{e_1}$, $v_\mathrm{c_1}^*$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
    legenda([0.81 0.62 0.18 0.34], {'$v_\mathrm{e_1}$', '$v_\mathrm{c_1}^*$'}, {[0 0 0],[0 0 0]+0.5})
    
    sp2 = subplot(length(data),2,i*2);
    hold on 
    box on
    plot(data{i}.verr.time, data{i}.verr.signals.values(:,2), '-', 'LineWidth', 1,'Color',[0 0 0]);
    plot(data{i}.vrr.time, data{i}.vrr.signals.values(:,2), '-', 'LineWidth', 1,'Color',[0 0 0]+0.5);
    ylabel('$v_\mathrm{e_2}$, $v_\mathrm{c_2}^*$')
    if i == length(data)
        xlabel('time [s]')
    end
    axis([0,50, -2, 2])
    legenda([0.81 0.62 0.18 0.34], {'$v_\mathrm{e_2}$', '$v_\mathrm{c_2}^*$'}, {[0 0 0],[0 0 0]+0.5})
end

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
            line([px+xs*0.02 tx-xs*0.02],[ty ty], 'LineStyle', '-', 'LineWidth', 1, 'Color', colors{i})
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