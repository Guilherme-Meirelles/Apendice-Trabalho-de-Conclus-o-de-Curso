
clear all

names = {'backstepping'};
controller = {'Backstepping Controller'};

data.qi = {'[-0.15; -0.2; 0]'};
data.d1 = {'0.9'};
data.d2 = {'8.0'};
data.d3 = {'3.0'};

open_system('backstepping_pert');

for i = 1:length(names)
    for j = 1:1
        set_param('backstepping_pert/diferential mobile robot', 'qi', data.qi{j})
        set_param('backstepping_pert/controller', 'd1', data.d1{j})
        set_param('backstepping_pert/controller', 'd2', data.d2{j})
        set_param('backstepping_pert/controller', 'd3', data.d3{j})

        sim('backstepping_pert')

        save(strcat(names{i}, '_pert_data.mat'), '-regexp', '^(?!(controller|names|data|i|j|tout|ans)$).')
    end    
end

bdclose('backstepping_pert');    





