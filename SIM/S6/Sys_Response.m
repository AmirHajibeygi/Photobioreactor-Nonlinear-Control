%% Simulink Result - IOFL + FeedForward

clc;
% clear;
close all;

%% Servo Tracking Mode (Step Change in Setpoint)

load_system('IOFL_FF1.slx');
options = simset('Solver', 'ode23s', 'SrcWorkspace', 'Current');
T = 1000;  % simulation time (h)

% Labels for plots
Lab = {'x (g/L)'; 'S1 (g/L)'; 'S2 (g/L)'; 'Q (g/L)'; 'L (g/L)'; ...
       'X_{total} (g/L)'; 'F_{in} (L/h)'; 'S1_{in} (g/L)'};

% Setpoint multipliers
Xp0 = [0.5; 1; 1.5];
lgda_track = {'-50%'; '0%'; '+50%'};  
nTrack = length(Xp0);

% cell arrays to store simulation results
Y_tr    = cell(1, nTrack);
X_tr    = cell(1, nTrack);
U_tr    = cell(1, nTrack);
Ysp_tr  = cell(1, nTrack);
time_tr = cell(1, nTrack);
H_tr    = cell(1, nTrack);
S1in_tr = cell(1, nTrack);   
ts_tr   = cell(1, nTrack); 

colorsTrack = hsv(nTrack);

for i = 1:nTrack
    Xp = Xp0(i);
    
    %sim('IOFL_FF1',[0,T],options);
    set_param('IOFL_FF1', 'SimulationCommand', 'start');

    % Retrieve results
    Y_tr{i}    = out.Y.Data;
    X_tr{i}    = out.X.Data;
    U_tr{i}    = out.U.Data;
    Ysp_tr{i}  = out.Ysp.Data;
    time_tr{i} = out.tout;
    S1in_tr{i} = 60 * (1 + out.S1in.Data / 100);  
    ts_tr{i}   = out.S1in.Time;

    % Extract state variables
    v = X_tr{i};
    for j = 1:5
        H_tr{i}{j} = v(:, j)';
    end
  
    if i == nTrack
        % Output, Input, and Disturbance
        figure
        for k = 1:nTrack       
            subplot(nTrack+1, 2, 2*k-1);
            hold on;
            
            plot(time_tr{k}, Ysp_tr{k}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
            plot(time_tr{k}, Y_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), ...
                 'DisplayName', ['Xp = ' lgda_track{k}]);
            
            xlabel('Time (h)');
            ylabel(Lab{6});
            title(['IOFL+FF Step Tracking: ' lgda_track{k}]);
            grid on;

            subplot(nTrack+1, 2, 2*k);
            hold on;
            
            plot(time_tr{k}, U_tr{k}, 'LineWidth', 1.5, 'Color', colorsTrack(k,:), ...
                 'DisplayName', ['Xp = ' lgda_track{k}]);
            
            xlabel('Time (h)');
            ylabel(Lab{7});
            grid on;
            
            if k == nTrack 
                subplot(nTrack+1, 2, [2*k+1, 2*k+2]);
                hold on;
                stairs(ts_tr{k}, S1in_tr{k}, 'LineWidth', 1.5, 'Color', 'k', ...
                       'DisplayName', ['Xp = ' lgda_track{k}]);
                
                xlabel('Time (h)');
                ylabel(Lab{8});
                grid on;
            end
        end

      
        % State Variables
        figure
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
                title('IOFL+FF: State Response during Step Tracking');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 2);
        lgd.FontSize = 10;
    end
end


%% Servo Tracking Mode (Sinusoidal Setpoint) 

load_system('IOFL_FF2.slx');

% Parameters for sinusoidal setpoint
A0    = [5; 5; 5];
w0    = [0.045; 0.01; 0.02];
Xss0  = [21.2702; 18.15; 10.34];
nSine = length(A0);

lgda_sine = {'A=5, w=0.045, Xss=21.27';
             'A=5, w=0.01,  Xss=18.15';
             'A=5, w=0.02,  Xss=10.34'};

% cell arrays to store simulation results
Y_sin    = cell(1, nSine);
X_sin    = cell(1, nSine);
U_sin    = cell(1, nSine);
Ysp_sin  = cell(1, nSine);
time_sin = cell(1, nSine);
H_sin    = cell(1, nSine);
S1in_sin = cell(1, nSine);
ts_sin   = cell(1, nSine);

colorsSine = hsv(nSine);

for i = 1:nSine
    A   = A0(i);
    w   = w0(i);
    Xss = Xss0(i);
    
    %sim('IOFL_FF2',[0,T],options);
    set_param('IOFL_FF2', 'SimulationCommand', 'start');

    Y_sin{i}    = out.Y.Data;
    X_sin{i}    = out.X.Data;
    U_sin{i}    = out.U.Data;
    Ysp_sin{i}  = out.Ysp.Data;
    time_sin{i} = out.tout;
    S1in_sin{i} = 60 * (1 + out.S1in.Data / 100);
    ts_sin{i}   = out.S1in.Time;

    % Extract state variables
    v = X_sin{i};
    for j = 1:5
        H_sin{i}{j} = v(:, j)';
    end

    
    if i == nSine
        % Output, Input, and Disturbance
        figure
        for k = 1:nSine
            subplot(nSine+1, 2, 2*k-1);
            hold on;
            
            plot(time_sin{k}, Ysp_sin{k}, 'k-', 'LineWidth', 1.5, 'DisplayName', 'Setpoint');
            plot(time_sin{k}, Y_sin{k}, 'LineWidth', 1.5, 'Color', colorsSine(k,:), ...
                 'DisplayName', lgda_sine{k});
            
            xlabel('Time (h)');
            ylabel(Lab{6});
            title(['IOFL+FF Sinusoidal Tracking: ' lgda_sine{k}]);
            grid on;

            subplot(nSine+1, 2, 2*k);
            hold on;
            
            plot(time_sin{k}, U_sin{k}, 'LineWidth', 1.5, 'Color', colorsSine(k,:), ...
                 'DisplayName', lgda_sine{k});
            
            xlabel('Time (h)');
            ylabel(Lab{7});
            grid on;

            if k == nSine
                subplot(nSine+1, 2,[2*k+1, 2*k+2]);
                hold on;
                
                stairs(ts_sin{k}, S1in_sin{k}, 'LineWidth', 1.5, 'Color', 'k', ...
                       'DisplayName', lgda_sine{k});
                
                xlabel('Time (h)');
                ylabel(Lab{8});
                grid on;
            end
        end

        % State Variables
        figure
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
                title('IOFL+FF: State Response during Sinusoidal Tracking');
            end
            grid on;
        end

        lgd = legend('Location', 'southoutside', 'NumColumns', 2);
        lgd.FontSize = 10;
    end
end