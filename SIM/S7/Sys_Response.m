%% Simulink Result - ISMC + SMO (Integral Sliding Mode Control with Sliding Mode Observer)

clc;
% clear;
close all;

%% Servo Tracking Mode (Step Change in Setpoint)

load_system('ISMC_SMO.slx');
options = simset('Solver', 'ode23s', 'SrcWorkspace', 'Current');
T = 1000;  % simulation time (h)

% Labels for plot
Lab = {'x (g/L)'; 'S1 (g/L)'; 'S2 (g/L)'; 'Q (g/L)'; 'L (g/L)'; ...
       'X_{total} (g/L)'; 'F_{in} (L/h)'; 'S1_{in} (g/L)'; 'S2_{in} (g/L)'};


% Setpoint multipliers
Xp0 = [0.5; 1; 1.5];
lgda_track = {'-50%'; '0%'; '+50%'};
nTrack = length(Xp0);

% cell arrays to store simulation results
Y_tr    = cell(1, nTrack);  
X_tr    = cell(1, nTrack);  
Xhat_tr = cell(1, nTrack);
e_tr    = cell(1, nTrack);
U_tr    = cell(1, nTrack);
Ysp_tr  = cell(1, nTrack);
time_tr = cell(1, nTrack);

H_tr    = cell(1, nTrack);
Hat_tr  = cell(1, nTrack);
O_tr    = cell(1, nTrack);

S1in_tr = cell(1, nTrack);
S2in_tr = cell(1, nTrack);
ts1_tr  = cell(1, nTrack);
ts2_tr  = cell(1, nTrack);

colorsTrack = hsv(nTrack);

for i = 1:nTrack

    Xp = Xp0(i);

    %sim('ISMC_SMO',[0,T],options);
    set_param('ISMC_SMO', 'SimulationCommand', 'start');

    % Retrieve results
    Y_tr{i}    = out.Y.Data;
    X_tr{i}    = out.X.Data;
    Xhat_tr{i} = out.Xhat.Data;
    e_tr{i}    = out.e_Obs.Data;
    U_tr{i}    = out.U.Data;
    Ysp_tr{i}  = out.Ysp.Data;
    time_tr{i} = out.tout;
    S1in_tr{i} = 60 * (1 + out.S1in.Data / 100);
    ts1_tr{i}  = out.S1in.Time;
    S2in_tr{i} = 20 * (1 + out.S2in.Data / 100);
    ts2_tr{i}  = out.S2in.Time;

    % Extract state variables
    v    = X_tr{i};
    vhat = Xhat_tr{i};
    ob   = e_tr{i};
    for j = 1:5
        H_tr{i}{j}   = v(:, j)';
        Hat_tr{i}{j} = vhat(:, j)';
        O_tr{i}{j}   = ob(:, j)';
    end

    if i == nTrack
        % Output, Input, and Disturbances
        figure
        for k = 1:nTrack
            subplot(nTrack + 1, 2, 2*k - 1);
            hold on;
            
            plot(time_tr{k}, Ysp_tr{k}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
            plot(time_tr{k}, Y_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), ...
                 'DisplayName', ['Xp = ' lgda_track{k}]);
            
            xlabel('Time (h)');
            ylabel(Lab{6});
            title(['ISMC+SMO Step Tracking: ' lgda_track{k}]);
            grid on;

            subplot(nTrack + 1, 2, 2*k);
            hold on;
           
            plot(time_tr{k}, U_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), ...
                 'DisplayName', ['Xp = ' lgda_track{k}]);
            
            xlabel('Time (h)');
            ylabel(Lab{7});
            grid on;

            if k == nTrack
                % S1_in
                subplot(nTrack + 1, 2, 2*k+1);
                hold on;
                stairs(ts1_tr{k}, S1in_tr{k}, 'LineWidth', 1.5, 'Color', 'k', ...
                       'DisplayName', 'S1_{in}');
                xlabel('Time (h)');
                ylabel(Lab{8});
                grid on;

                % S2_in
                subplot(nTrack + 1, 2, 2*k+2);
                hold on;
                stairs(ts2_tr{k}, S2in_tr{k}, 'LineWidth', 1.5, 'Color', 'k', ...
                       'DisplayName', 'S2_{in}');
                xlabel('Time (h)');
                ylabel(Lab{9});
                grid on;
            end
        end

        % Actual and Estimated States Variables
        figure
        for j = 1:5
            % Actual states
            subplot(2, 5, j);
            hold on;
            
            for k = 1:nTrack
                plot(time_tr{k}, H_tr{k}{j}, 'LineWidth', 1.5, ...
                     'Color', colorsTrack(k,:), 'DisplayName', ['Xp = ' lgda_track{k}]);
            end
            
            ylabel(['Actual ' Lab{j}]);
            xlabel('Time (h)');
            
            if j == 3
                title('ISMC+SMO: Actual State Variables');
            end
            grid on;
            
            if j == 1
                legend('Location', 'best', 'FontSize', 8);
            end

            % Estimated States Variables
            subplot(2, 5, j+5);
            
            hold on;
            for k = 1:nTrack
                plot(time_tr{k}, Hat_tr{k}{j}, 'LineWidth', 1.5, ...
                     'Color', colorsTrack(k,:), 'DisplayName', ['Xp = ' lgda_track{k}]);
            end
            
            ylabel(['Estimated ' Lab{j}]);
            xlabel('Time (h)');
            
            if j == 3
                title('ISMC+SMO: Estimated State Variables');
            end
            grid on;
        end

        % Estimation Errors
        figure;
        for j = 1:5
            subplot(2, 3, j);
            hold on;
            
            for k = 1:nTrack
                plot(time_tr{k}, O_tr{k}{j}, 'LineWidth', 1.5, ...
                     'Color', colorsTrack(k,:), 'DisplayName', ['Xp = ' lgda_track{k}]);
            end
            
            ylabel(['Error in ' Lab{j}]);
            xlabel('Time (h)');
            
            if j == 2
                title('ISMC+SMO: Estimation Errors');
            end
            
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 2);
        lgd.FontSize = 10;

    end
end 
