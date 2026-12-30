%% Simulink Result - ISMC Method (Integral Sliding Mode Control)

clc;
% clear;
close all;

%% Regulatory Mode (Disturbance Rejection) 

load_system('Regulation_ISMC.slx');
options = simset('Solver', 'ode23s', 'SrcWorkspace', 'Current');
T = 1000;  % simulation time (h)

% Labels for plots
Lab = {'x (g/L)'; 'S1 (g/L)'; 'S2 (g/L)'; 'Q (g/L)'; 'L (g/L)'; ...
       'X_{total} (g/L)'; 'F_{in} (L/h)'};

% Disturbance magnitudes (in percent)
S1in0 = [-70; -50; -20; 20; 50; 70];
lgda  = {'-70%'; '-50%'; '-20%'; '+20%'; '+50%'; '+70%'};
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
    Xp   = 1;          % nominal setpoint multiplier (fixed)

    %sim('Regulation_ISMC',[0,T],options);
    set_param('Regulation_ISMC', 'SimulationCommand', 'start');

    % Retrieve results
    Y_{i}    = out.Y.Data;
    X_{i}    = out.X.Data;
    U_{i}    = out.U.Data;
    Ysp_{i}  = out.Ysp.Data;
    time_{i} = out.tout;

    % Extract individual state variables
    v = X_{i};
    for j = 1:5
        H_{i}{j} = v(:,j)';
    end

    if i == nReg
        % Output (X_total) and Manipulated Variable (Fin)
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
        title('ISMC: System Response to S1_{in} Disturbance Step Change');
        grid on;

        subplot(2,1,2);
        hold on;
        
        for k = 1:nReg
            plot(time_{k}, U_{k}, 'LineWidth', 1.5, 'Color', colorsReg(k,:), ...
                 'DisplayName', lgda{k});
        end
        
        xlabel('Time (h)');
        ylabel(Lab{7});
        grid on;

        lgd = legend('Location', 'southoutside', 'NumColumns', 3);
        lgd.FontSize = 10;

        % State Variables
        figure

        for j = 1:5
            subplot(2, 3, j);
            hold on;
            for k = 1:nReg
                plot(time_{k}, H_{k}{j}, 'LineWidth', 1.5, ...
                     'Color', colorsReg(k,:), 'DisplayName', lgda{k});
            end
            
            ylabel(Lab{j});
            xlabel('Time (h)');
            
            if j == 2
                title('ISMC: State Response to S1_{in} Disturbance Step Change');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 3);
        lgd.FontSize = 10;
    end
end

%% Servo Tracking Mode (Step Change in Setpoint)

% Setpoint multipliers
Xp0 = [0.1; 0.5; 1.5; 1.9];
lgda_track = {'-90%'; '-50%'; '+50%'; '+90%'};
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
    Xp   = Xp0(i);
    S1in = 0;   % no disturbance
    
    %sim('Regulation_ISMC',[0,T],options);
    set_param('Regulation_ISMC', 'SimulationCommand', 'start');

    Y_tr{i}    = out.Y.Data;
    X_tr{i}    = out.X.Data;
    U_tr{i}    = out.U.Data;
    Ysp_tr{i}  = out.Ysp.Data;
    time_tr{i} = out.tout;

    % Extract state variables
    v = X_tr{i};
    for j = 1:5
        H_tr{i}{j} = v(:, j)';
    end

    if i == nTrack
        % Output (X_total) & Manipulated Variable (Fin)
        figure
        for k = 1:nTrack
            % Left column: Output (X_total) with setpoint
            subplot(nTrack, 2, 2*k-1);
            hold on;
            
            plot(time_tr{k}, Ysp_tr{k}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
            plot(time_tr{k}, Y_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), ...
                 'DisplayName', ['Xp = ' lgda_track{k}]);
            
            xlabel('Time (h)');
            ylabel(Lab{6});
            title(['ISMC Tracking: ' lgda_track{k}]);
            grid on;

            % Right column: Manipulated variable (Fin)
            subplot(nTrack, 2, 2*k);
            hold on;
            
            plot(time_tr{k}, U_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), ...
                 'DisplayName', ['Xp = ' lgda_track{k}]);
            
            xlabel('Time (h)');
            ylabel(Lab{7});
            grid on;
        end

        % State Variables
        figure;
        for j = 1:5
            subplot(2, 3, j);
            hold on;
            
            for k = 1:nTrack
                plot(time_tr{k}, H_tr{k}{j}, 'LineWidth', 1.5, ...
                     'Color', colorsTrack(k,:), 'DisplayName', ['Xp = ' lgda_track{k}]);
            end
            
            ylabel(Lab{j});
            xlabel('Time (h)');
            
            if j == 2
                title('ISMC: State Response during Setpoint Tracking');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 2);
        lgd.FontSize = 10;
    end
end

%% Servo Tracking Mode (Sinusoidal Setpoint)

load_system('Servotracking_ISMC.slx');

% Parameters for sinusoidal setpoint
A0    = [5; 5; 5];
w0    = [0.045; 0.01; 0.02];
Xss0  = [21.2702; 18.15; 10.34];
nSine = length(A0);

lgda_sine = {'A=5, w=0.045, Xss=21.27';
             'A=4, w=0.01,  Xss=18.15';
             'A=5, w=0.02,  Xss=10.34'};

% cell arrays to store simulation results
Y_sin    = cell(1, nSine);
X_sin    = cell(1, nSine);
U_sin    = cell(1, nSine);
Ysp_sin  = cell(1, nSine);
time_sin = cell(1, nSine);
H_sin    = cell(1, nSine);

colorsSine = hsv(nSine);

for i = 1:nSine
    A   = A0(i);
    w   = w0(i);
    Xss = Xss0(i);
    
    %sim('Servotracking_ISMC',[0,T],options);
    set_param('Servotracking_ISMC', 'SimulationCommand', 'start');

    Y_sin{i}    = out.Y.Data;
    X_sin{i}    = out.X.Data;
    U_sin{i}    = out.U.Data;
    Ysp_sin{i}  = out.Ysp.Data;
    time_sin{i} = out.tout;

    % Extract state variables
    v = X_sin{i};
    for j = 1:5
        H_sin{i}{j} = v(:, j)';
    end

    if i == nSine
        % Output (X_total) & Manipulated Variable (Fin)
        figure
        for k = 1:nSine
            % Left column: Output (X_total) with setpoint
            subplot(nSine, 2, 2*k-1);
            hold on;
            
            plot(time_sin{k}, Ysp_sin{k}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
            plot(time_sin{k}, Y_sin{k}, 'LineWidth', 1.5, 'Color', colorsSine(k,:), ...
                 'DisplayName', lgda_sine{k});
            
            xlabel('Time (h)');
            ylabel(Lab{6});
            title(['ISMC Sinusoidal Tracking: ' lgda_sine{k}]);
            grid on;

            % Right column: Manipulated variable (Fin)
            subplot(nSine, 2, 2*k);
            hold on;
            
            plot(time_sin{k}, U_sin{k}, 'LineWidth', 1.5, 'Color', colorsSine(k,:), ...
                 'DisplayName', lgda_sine{k});
            
            xlabel('Time (h)');
            ylabel(Lab{7});
            grid on;
        end

        % State Variables
        figure;
        for j = 1:5
            subplot(2, 3, j);
            hold on;
            
            for k = 1:nSine
                plot(time_sin{k}, H_sin{k}{j}, 'LineWidth', 1.5, ...
                     'Color', colorsSine(k,:), 'DisplayName', lgda_sine{k});
            end
            
            ylabel(Lab{j});
            xlabel('Time (h)');
            
            if j == 2
                title('ISMC: State Response during Sinusoidal Tracking');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 2);
        lgd.FontSize = 10;
    end
end


%% Uncertain Model with 50% Constant Disturbance & Step Tracking

load_system('UnC_ISMC.slx');

% Setpoint multipliers
Xp0_unc = [0.5; 0.9; 1.2; 1.5];
lgda_unc = {'-50%'; '-10%'; '+20%'; '+50%'};
nUnc = length(Xp0_unc);

% cell arrays to store simulation results
Y_unc    = cell(1, nUnc);
X_unc    = cell(1, nUnc);
U_unc    = cell(1, nUnc);
Ysp_unc  = cell(1, nUnc);
time_unc = cell(1, nUnc);
H_unc    = cell(1, nUnc);

colorsUnc = hsv(nUnc);

for i = 1:nUnc
    Xp = Xp0_unc(i);
    S1in = 50;   % constant 50% disturbance
    
    %sim('UnC_ISMC',[0,T],options);
    set_param('UnC_ISMC', 'SimulationCommand', 'start');

    Y_unc{i}    = out.Y.Data;
    X_unc{i}    = out.X.Data;
    U_unc{i}    = out.U.Data;
    Ysp_unc{i}  = out.Ysp.Data;
    time_unc{i} = out.tout;

    % Extract state variables
    v = X_unc{i};
    for j = 1:5
        H_unc{i}{j} = v(:, j)';
    end

    if i == nUnc
        % Output (X_total) & Manipulated Variable (Fin)
        figure
        for k = 1:nUnc
            % Left column: Output (X_total) with setpoint
            subplot(nUnc, 2, 2*k-1);
            hold on;
            
            plot(time_unc{k}, Ysp_unc{k}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
            plot(time_unc{k}, Y_unc{k}, 'LineWidth', 1.5, 'Color', colorsUnc(k,:), ...
                 'DisplayName', ['Xp = ' lgda_unc{k}]);
            
            xlabel('Time (h)');
            ylabel(Lab{6});
            title(['Uncertain Model Tracking: ' lgda_unc{k}]);
            grid on;

            % Right column: Manipulated variable (Fin)
            subplot(nUnc, 2, 2*k);
            hold on;
            plot(time_unc{k}, U_unc{k}, 'LineWidth', 1.5, 'Color', colorsUnc(k,:), ...
                 'DisplayName', ['Xp = ' lgda_unc{k}]);
            xlabel('Time (h)');
            ylabel(Lab{7});
            grid on;
        end


        % State Variables
        figure
        for j = 1:5
            subplot(2, 3, j);
            hold on;
            
            for k = 1:nUnc
                plot(time_unc{k}, H_unc{k}{j}, 'LineWidth', 1.5, ...
                     'Color', colorsUnc(k,:), 'DisplayName', ['Xp = ' lgda_unc{k}]);
            end
            
            ylabel(Lab{j});
            xlabel('Time (h)');
            
            if j == 2
                title('ISMC (Uncertain): State Response during Tracking');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 2);
        lgd.FontSize = 10;
    end
end