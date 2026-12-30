%% Simulink Result - ZN method for Controlling Sys.

clc;
%clear;
close all;

%% Regulatory Mode (Disturbance Rejection)

load_system('CloseLoop_ZN.slx');
options = simset('Solver', 'ode23s', 'SrcWorkspace', 'Current');
T = 1000;  % simulation time (h)

% Labels for plots
Lab = {'x (g/L)'; 'S1 (g/L)'; 'S2 (g/L)'; 'Q (g/L)'; 'L (g/L)'; ...
       'X_{total} (g/L)'; 'F_{in} (L/h)'};

% Disturbance magnitudes (in percent)
S1in0 = [-20; -10; -5; 10; 20; 50];
lgda  = {'-20%'; '-10%'; '-5%'; '+10%'; '+20%'; '+50%'};
nReg  = length(S1in0);

% cell arrays to store simulation results
Y_    = cell(1, nReg);
X_    = cell(1, nReg);
U_    = cell(1, nReg);
Ysp_  = cell(1, nReg);
time_ = cell(1, nReg);
H_    = cell(1, nReg);

colorsReg = hsv(nReg);

for i = 1:nReg
    S1in = S1in0(i);
    Xp = 1;   % nominal setpoint multiplier (fixed in regulatory mode)
    
    %sim('CloseLoop_ZN',[0,T],options);
    set_param('CloseLoop_ZN', 'SimulationCommand', 'start');

    % Retrieve results
    Y_{i}    = out.Y.Data;
    X_{i}    = out.X.Data;
    U_{i}    = out.U.Data;
    Ysp_{i}  = out.Ysp.Data;
    time_{i} = out.tout;

    % Extract state variables
    v = X_{i};

    for j = 1:5
        H_{i}{j} = v(:,j)';
    end

    if i == nReg
        % Output (X_total) & Manipulated Variable (Fin)
        figure;
        subplot(2,1,1);
        hold on;

        % Plot setpoint
        plot(time_{i}, Ysp_{i}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
        
        % Plot responses
        for k = 1:nReg
            plot(time_{k}, Y_{k}, 'LineWidth', 1.5, 'Color', colorsReg(k,:), 'DisplayName', lgda{k});
        end

        xlabel('Time (h)');
        ylabel(Lab{6});
        title('System Response to S1_{in} Disturbance Step Change');
        grid on;

        subplot(2,1,2);
        hold on;

        for k = 1:nReg
            plot(time_{k}, U_{k}, 'LineWidth', 1.5, 'Color', colorsReg(k,:), 'DisplayName', lgda{k});
        end

        xlabel('Time (h)');
        ylabel(Lab{7});
        grid on;

        lgd = legend('Location', 'southoutside', 'NumColumns', 3);
        lgd.FontSize = 10;

        % State Variables
        figure;

        for j = 1:5
            subplot(2,3,j);
            hold on;
            for k = 1:nReg
                plot(time_{k}, H_{k}{j}, 'LineWidth', 1.5, 'Color', colorsReg(k,:), 'DisplayName', lgda{k});
            end
 
            ylabel(Lab{j});
            xlabel('Time (h)');
 
            if j == 2
                title('System Response to S1_{in} Disturbance Step Change');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 3);
        lgd.FontSize = 10;
    end
end


%% Servo Tracking Mode 

% Setpoint multipliers
Xp0 = [0.7; 0.9; 1.0; 1.1];
lgda_track = {'-30%'; '-10%'; '0%'; '+10%'};
nTrack = length(Xp0);

% cell arrays to store simulation results
Y_tr    = cell(1, nTrack);
X_tr    = cell(1, nTrack);
U_tr    = cell(1, nTrack);
Ysp_tr  = cell(1, nTrack);
time_tr = cell(1, nTrack);
H_tr    = cell(1, nTrack);

colorsTrack = hsv(nTrack);

for i = 1:nTrack
    Xp = Xp0(i);
    S1in = 0;   % no disturbance
    
    %sim('CloseLoop_ZN',[0,T],options);
    set_param('CloseLoop_ZN', 'SimulationCommand', 'start');

    Y_tr{i}    = out.Y.Data;
    X_tr{i}    = out.X.Data;
    U_tr{i}    = out.U.Data;
    Ysp_tr{i}  = out.Ysp.Data;
    time_tr{i} = out.tout;

    % Extract state variables
    v = X_tr{i};
    for j = 1:5
        H_tr{i}{j} = v(:,j)';
    end

    if i == nTrack
        % Output (X_total) & Manipulated Variable (Fin) 
        figure;

        for k = 1:nTrack
            % Left column: Output (X_total) with setpoint
            subplot(nTrack, 2, 2*k-1);
            hold on;

            plot(time_tr{k}, Ysp_tr{k}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
            plot(time_tr{k}, Y_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), 'DisplayName', ['Xp = ' lgda_track{k}]);

            xlabel('Time (h)');
            ylabel(Lab{6});
            title(['Tracking: ' lgda_track{k}]);
            grid on;

            % Right column: Manipulated variable (Fin)
            subplot(nTrack, 2, 2*k);
            hold on;
            
            plot(time_tr{k}, U_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), 'DisplayName', ['Xp = ' lgda_track{k}]);

            xlabel('Time (h)');
            ylabel(Lab{7});
            grid on;
        end


        % State Variables
        figure;

        for j = 1:5
            subplot(2,3,j);
            hold on;
            for k = 1:nTrack
                plot(time_tr{k}, H_tr{k}{j}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), ...
                     'DisplayName', ['Xp = ' lgda_track{k}]);
            end
 
            ylabel(Lab{j});
            xlabel('Time (h)');
  
            if j == 2
                title('State Response during Setpoint Tracking');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 2);
        lgd.FontSize = 10;
    end
end
