%% Simulink Result

% options = simset('Solver','ode23s','SrcWorkspace','Current');
% T = 1500;
% out = sim('OpenLoop',[0,T],options)


time = out.X.time';        
X    = out.X.Data;         
Y    = out.Y.Data;         

figure

subplot(2,1,1)
plot(time, squeeze(Y(1,1,:)), 'k-', 'LineWidth', 2);

ylim([0, 1.02 * max(Y(:))]);

xlabel('Time (h)');
ylabel('Total Biomass (g/L)');
title('Output Variable (X_{total}) ');
grid on;


subplot(2,1,2)
hold on

plot(time, squeeze(X(1,1,:)), 'LineWidth', 2, 'Color', [1 0 0], 'DisplayName', 'x');
plot(time, squeeze(X(2,1,:)), 'LineWidth', 2, 'Color', [0 1 0], 'DisplayName', 'S1');
plot(time, squeeze(X(3,1,:)), 'LineWidth', 2, 'Color', [0 0 1], 'DisplayName', 'S2');
plot(time, squeeze(X(4,1,:)), 'LineWidth', 2, 'Color', [0.4940 0.1840 0.5560], 'DisplayName', 'Q');
plot(time, squeeze(X(5,1,:)), 'LineWidth', 2, 'Color', [0.9290 0.6940 0.1250], 'DisplayName', 'L');

ylim([0, 1.02 * max(X(:))]);

xlabel('Time (h)');
ylabel('Concentration (g/L)');
title('State Variables');

lgd = legend('NumColumns', 2, 'Location', 'northeast');
lgd.FontSize = 10;

grid on;
hold off