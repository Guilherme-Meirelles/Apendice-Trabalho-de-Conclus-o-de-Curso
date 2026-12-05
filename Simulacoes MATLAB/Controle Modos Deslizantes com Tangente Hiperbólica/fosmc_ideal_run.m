
clear all

%names = {'fosmca', 'fosmcb', 'fosmcc', 'fosmcd'};
names = {'fosmcb'};
%controller = {'FOSMCA Controller', 'FOSMCB Controller', 'FOSMCC Controller', 'FOSMCD Controller'};
controller = {'FOSMCB Controller'};

data.qi = {'[-0.15; -0.2; 0]'};
data.lbd1 = {'1.5'};
data.lbd2 = {'6.0'};
data.lbd3 = {'1.0'};
data.g1 = {'0.1'};
data.g2 = {'0.3'};
data.k1 = {'0.1'};
data.k2 = {'0.1'};
data.a = {'0.2'};
data.a1 = {'20'};
data.a2 = {'20'};


open_system('fosmc_ideal');

for i = 1:length(names)
    for j = 1:1
        set_param('fosmc_ideal/diferential mobile robot', 'qi', data.qi{j})
        set_param('fosmc_ideal/controller', 'u_flag', controller{i})
        set_param('fosmc_ideal/controller', 'lbd1', data.lbd1{j})
        set_param('fosmc_ideal/controller', 'lbd2', data.lbd2{j})
        set_param('fosmc_ideal/controller', 'lbd3', data.lbd3{j})
        set_param('fosmc_ideal/controller', 'g1', data.g1{j})
        set_param('fosmc_ideal/controller', 'g2', data.g2{j})
        set_param('fosmc_ideal/controller', 'k1', data.k1{j})
        set_param('fosmc_ideal/controller', 'k2', data.k2{j})
        set_param('fosmc_ideal/controller', 'alpha', data.a{j})
        set_param('fosmc_pert/controller', 'a1', data.a1{j})
        set_param('fosmc_pert/controller', 'a1', data.a1{j})

        sim('fosmc_ideal')

        save(strcat(names{i}, '_ideal_data.mat'), '-regexp', '^(?!(controller|names|data|i|j|tout|ans)$).')
    end    
end

bdclose('fosmc_ideal');    





