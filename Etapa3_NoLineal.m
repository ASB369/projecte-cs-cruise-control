%% ETAPA 3 - Control PI y PID (Ziegler-Nichols) sobre el coche no lineal
% Usa el modelo SysTrabajoCS_Fase1.slx. Dibuja la salida del sistema (velocidad)
% y la salida del controlador (u) con los dos controladores superpuestos.
% El ensayo (referencia, pendiente o viento) se elige con los Manual Switch del modelo.

% Si todavía no existe el modelo identificado, lo calcula (Etapa 1)
if ~exist('T_alfaro', 'var')
    TrabajoCS_Fase1;
end

modelo = 'SysTrabajoCS_Fase1';
tf   = 800;   % duración de la simulación (s)
beta = 1;     % peso de la referencia en la acción proporcional

%% PI-ZN
Kp = 0.9 * T_alfaro / (K * L_alfaro);
Ti = L_alfaro / 0.3;
Td = 0;
nl_PI = sim(modelo, 'StopTime', num2str(tf), 'MaxStep', '0.05');

%% PID-ZN
Kp = 1.2 * T_alfaro / (K * L_alfaro);
Ti = 2 * L_alfaro;
Td = 0.5 * L_alfaro;
nl_PID = sim(modelo, 'StopTime', num2str(tf), 'MaxStep', '0.05');

%% Índices de evaluación (valor al final de la simulación)
final = @(s) s.Data(end);
fprintf('\n          Seguimiento   Consumo   Suavidad\n');
fprintf('PI-ZN    %11.2f %9.2f %10.2f\n', final(nl_PI.SpeedEvaluation),  final(nl_PI.Consum),  final(nl_PI.Smoothness));
fprintf('PID-ZN   %11.2f %9.2f %10.2f\n', final(nl_PID.SpeedEvaluation), final(nl_PID.Consum), final(nl_PID.Smoothness));

%% Gráfico: salida del sistema y salida del controlador
c_PI  = [0.00 0.45 0.74];   % mismos colores que en la Etapa 2
c_PID = [0.85 0.33 0.10];
fig_nl = figure('Position', [100 100 900 650]);
tl = tiledlayout(fig_nl, 2, 1, 'TileSpacing', 'compact');

% --- Salida del sistema (la referencia es incremental: se le suman los 90 km/h)
ax1 = nexttile(tl); hold(ax1, 'on'); grid(ax1, 'on');
plot(ax1, nl_PI.v.Time,  squeeze(nl_PI.v.Data),  'Color', c_PI,  'LineWidth', 1.5, 'DisplayName', 'PI-ZN');
plot(ax1, nl_PID.v.Time, squeeze(nl_PID.v.Data), 'Color', c_PID, 'LineWidth', 1.5, 'DisplayName', 'PID-ZN');
plot(ax1, nl_PI.vr.Time, 90 + squeeze(nl_PI.vr.Data), '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1, 'DisplayName', 'Referencia');
ylabel(ax1, 'Velocidad (km/h)');
title(ax1, 'Salida del sistema');
legend(ax1, 'Location', 'southwest');

% --- Salida del controlador
ax2 = nexttile(tl); hold(ax2, 'on'); grid(ax2, 'on');
plot(ax2, nl_PI.u.Time,  squeeze(nl_PI.u.Data),  'Color', c_PI,  'LineWidth', 1.5, 'DisplayName', 'PI-ZN');
plot(ax2, nl_PID.u.Time, squeeze(nl_PID.u.Data), 'Color', c_PID, 'LineWidth', 1.5, 'DisplayName', 'PID-ZN');
xlabel(ax2, 'Tiempo (s)'); ylabel(ax2, 'u');
title(ax2, 'Salida del controlador');
ylim(ax2, [-4.5 4.5]);
legend(ax2, 'Location', 'southwest');

linkaxes([ax1 ax2], 'x');   % al hacer zoom en un panel, el otro lo sigue
xlim(ax1, [0 tf]);
