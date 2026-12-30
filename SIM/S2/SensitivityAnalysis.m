%% Sensitivity Analysis - Open-Loop System Response to Input Step Changes
% sensitivity analysis by applying ±20% and ±5% step
% changes to four input parameters (Fin, I0, S1in, S2in)

clc;
clear;
close all;

load_system('OpenLoop_Sen.slx');
options = simset('Solver', 'ode23s', 'SrcWorkspace', 'Current');
T = 700;  % Simulation time

% Define perturbation levels (in percent)
Order = [20, 5, -20, -5];

% Define labels & titles
Lab = {'x (g/L)'; 'S1 (g/L)'; 'S2 (g/L)'; 'Q (g/L)'; 'L (g/L)'; 'X_{total} (g/L)'};

Tit = {'System Response to F_{in} Step Change';
       'System Response to I_{0} Step Change';
       'System Response to S1_{in} Step Change';
       'System Response to S2_{in} Step Change'};

% Define perturbation patterns
Fin  = [Order, zeros(1, 12)];              % Perturbations for Fin (first 4 positions)
I0   = [zeros(1, 4), Order, zeros(1, 8)];  % Perturbations for I0 (positions 5-8)
S1in = [zeros(1, 8), Order, zeros(1, 4)];  % Perturbations for S1in (positions 9-12)
S2in = [zeros(1, 12), Order];              % Perturbations for S2in (positions 13-16)

% cell arrays to store simulation results
X_    = cell(1, 16);
Y_    = cell(1, 16);
time_ = cell(1, 16);
H_    = cell(1, 16);
G_    = cell(1, 16);

% Main simulation loop
for i = 1:16

    % Extract perturbation values
    Fin0  = Fin(i);
    IU0   = I0(i);
    S1in0 = S1in(i);
    S2in0 = S2in(i);

    %sim('OpenLoop_Sen',[0,T],options);
    set_param('OpenLoop_Sen', 'SimulationCommand', 'start');

    % Simulation results
    time_{i} = out.tout;
    X_{i}    = out.X.Data; 
    Y_{i}    = out.Y.Data;

    % Store state variables + output variable 
    v = X_{i};
    for j = 1:5
        H_{i}{j} = squeeze(v(j, 1, :));
    end

    G_{i} = squeeze(Y_{i});

    if mod(i,4) == 0
        k = floor(i/4); 

        figure;

        % Plot state variables
        for j = 1:5
            subplot(2,3,j);
            hold on;

            plot(time_{i-3}, H_{i-3}{j}, 'LineWidth', 1.5, 'DisplayName', '+20%');
            plot(time_{i-2}, H_{i-2}{j}, 'LineWidth', 1.5, 'DisplayName', '+5%');
            plot(time_{i-1}, H_{i-1}{j}, 'LineWidth', 1.5, 'DisplayName', '-20%');
            plot(time_{i},   H_{i}{j},   'LineWidth', 1.5, 'DisplayName', '-5%');

            ylabel(Lab{j});
            xlabel('Time (h)'); 

            if j == 2
                title(Tit{k});
            end
            grid on;

        end

        % Plot output variable
        subplot(2,3,6);
        hold on;

        plot(time_{i-3}, G_{i-3}, 'LineWidth', 1.5, 'DisplayName', '+20%');
        plot(time_{i-2}, G_{i-2}, 'LineWidth', 1.5, 'DisplayName', '+5%');
        plot(time_{i-1}, G_{i-1}, 'LineWidth', 1.5, 'DisplayName', '-20%');
        plot(time_{i},   G_{i},   'LineWidth', 1.5, 'DisplayName', '-5%');
        
        xlabel('Time (h)');
        ylabel(Lab{6});
        grid on;

        lgd = legend('NumColumns', 2, 'Location', 'southoutside');
        lgd.FontSize = 10;

    end
end