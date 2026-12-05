
clear all


names = {'fosmc'};

controller = {'FOSMC Controller'};

data.qi = {'[-0.15; -0.2; 0]'};
data.lbd1_min = {'0.75'};
data.lbd2_min = {'3.0'};
data.lbd3_min = {'0.5'};
data.lbd1_max = {'3.0'};
data.lbd2_max = {'12.0'};
data.lbd3_max = {'2.0'};
data.r = {'0.08'};
data.d1 = {'[-0.3 -0.2 -0.1 0 0.1 0.2 0.3]'};
data.d2 = {'[-0.5 -0.33 -0.16 0 0.16 0.33 0.5]'};
data.delta1 = {'0.15'};
data.delta2 = {'0.15'};
data.k1 = {'0.1'};
data.k2 = {'0.1'};
data.gamma1 = {'3'};
data.gamma2 = {'2'};
data.a1 = {'1'};
data.a2 = {'1'};

open_system('fosmc_ideal_fuzzy');

for i = 1:length(names)
    for j = 1:1
        set_param('fosmc_ideal_fuzzy/diferential mobile robot', 'qi', data.qi{j})
        set_param('fosmc_ideal_fuzzy/controller', 'lbd1_min', data.lbd1_min{j})
        set_param('fosmc_ideal_fuzzy/controller', 'lbd2_min', data.lbd2_min{j})
        set_param('fosmc_ideal_fuzzy/controller', 'lbd3_min', data.lbd3_min{j})
        set_param('fosmc_ideal_fuzzy/controller', 'lbd1_max', data.lbd1_max{j})
        set_param('fosmc_ideal_fuzzy/controller', 'lbd2_max', data.lbd2_max{j})
        set_param('fosmc_ideal_fuzzy/controller', 'lbd3_max', data.lbd3_max{j})
        set_param('fosmc_ideal_fuzzy/controller', 'r', data.r{j})
        set_param('fosmc_ideal_fuzzy/controller', 'delta1', data.delta1{j})
        set_param('fosmc_ideal_fuzzy/controller', 'delta2', data.delta2{j})
        set_param('fosmc_ideal_fuzzy/controller', 'd1', data.d1{j})
        set_param('fosmc_ideal_fuzzy/controller', 'd2', data.d2{j})
        set_param('fosmc_ideal_fuzzy/controller', 'a1', data.a1{j})
        set_param('fosmc_ideal_fuzzy/controller', 'a2', data.a2{j})
        set_param('fosmc_ideal_fuzzy/controller', 'k1', data.k1{j})
        set_param('fosmc_ideal_fuzzy/controller', 'k2', data.k2{j})
        set_param('fosmc_ideal_fuzzy/controller', 'gamma1', data.gamma1{j})
        set_param('fosmc_ideal_fuzzy/controller', 'gamma2', data.gamma2{j})
   

        sim('fosmc_ideal_fuzzy')

        save(strcat(names{i}, '_ideal_fuzzy_data.mat'), '-regexp', '^(?!(controller|names|data|i|j|tout|ans)$).')
    end    
end

bdclose('fosmc_ideal_fuzzy'); 