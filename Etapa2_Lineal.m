%% ETAPA 2 - Control PI y PID (Ziegler-Nichols) sobre el modelo lineal
% Usa el modelo SysLineal_Fase1.slx: PID2GdL + modelo de Alfaro.
%   - Referencia:   escalón unitario en t = 5 s
%   - Perturbación: escalón unitario a la entrada de la planta en t = tf/2

% Si todavía no existe el modelo identificado, lo calcula (Etapa 1)
if ~exist('T_alfaro', 'var')
    TrabajoCS_Fase1;
end

tf   = 100;   % duración de la simulación (s)
beta = 1;     % peso de la referencia en la acción proporcional

%% PI-ZN (tabla de lazo abierto, diapositiva 16 de ReglesSintoniaPID.pdf)
Kp = 0.9 * T_alfaro / (K * L_alfaro);
Ti = L_alfaro / 0.3;
Td = 0;
fprintf('\nPI-ZN : Kp = %.4f   Ti = %.3f s   Td = %.3f s\n', Kp, Ti, Td);
out_PI = sim('SysLineal_Fase1');

%% PID-ZN  <-- COMPLETAR: cambia los NaN por las fórmulas de la fila PID
Kp = 1.2 * T_alfaro / (K * L_alfaro);
Ti = 2 * L_alfaro;
Td = 0.5 * L_alfaro;
hay_PID = ~any(isnan([Kp Ti Td]));   % mientras haya un NaN, el PID no se simula
if hay_PID
    fprintf('PID-ZN: Kp = %.4f   Ti = %.3f s   Td = %.3f s\n', Kp, Ti, Td);
    out_PID = sim('SysLineal_Fase1');
end

%% Gráfico: salida y acción de control
c_PI  = [0.00 0.45 0.74];   % mismo color para cada controlador en los dos paneles
c_PID = [0.85 0.33 0.10];
figure('Position', [100 100 800 600]);
tl = tiledlayout(2, 1, 'TileSpacing', 'compact');

ax1 = nexttile(tl); hold(ax1, 'on'); grid(ax1, 'on');
plot(ax1, out_PI.r_lin.Time, squeeze(out_PI.r_lin.Data), 'k--', 'DisplayName', 'Referencia');
plot(ax1, out_PI.y_lin.Time, squeeze(out_PI.y_lin.Data), 'Color', c_PI, 'LineWidth', 1.5, 'DisplayName', 'PI-ZN');
ylabel(ax1, '\Deltav (km/h)');
title(ax1, 'Control sobre el modelo lineal');

ax2 = nexttile(tl); hold(ax2, 'on'); grid(ax2, 'on');
plot(ax2, out_PI.u_lin.Time, squeeze(out_PI.u_lin.Data), 'Color', c_PI, 'LineWidth', 1.5, 'DisplayName', 'PI-ZN');
xlabel(ax2, 'Tiempo (s)'); ylabel(ax2, 'u');

if hay_PID
    plot(ax1, out_PID.y_lin.Time, squeeze(out_PID.y_lin.Data), 'Color', c_PID, 'LineWidth', 1.5, 'DisplayName', 'PID-ZN');
    plot(ax2, out_PID.u_lin.Time, squeeze(out_PID.u_lin.Data), 'Color', c_PID, 'LineWidth', 1.5, 'DisplayName', 'PID-ZN');
end
legend(ax1, 'Location', 'northwest');
