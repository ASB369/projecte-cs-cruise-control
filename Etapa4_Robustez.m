%% ETAPA 4 - Tarea 4.6: robustez del controlador final
% Se cambian la masa del coche (+20 %) y el punto de trabajo (110 km/h), sin volver a sintonizar.
% Cada simulación: escalón de referencia desde 90 km/h en t = 0 y bajada de 5 grados de 350 a 400 s.

if ~exist('sint', 'var') || numel(sint) < 6
    Etapa4_Sintonias;
end

modelo   = 'SysTrabajoCS_Fase1';
load_system(modelo);
exportar = false;   % true: guarda la figura en Informe/figuras

ctrl = sint([4 6]);          % PID-López (elegido) y PID-uSORT2 (para comparar)
ctrl(1).beta = 0.35;
ctrl(1).Ti   = 1.2 * ctrl(1).Ti;   % ajuste manual, igual que en TrabajoCS_Fase1.m

% Casos: nombre, escalón (km/h), masa (kg)
casos = {'Nominal: a 95 km/h, 1000 kg',  5, 1000
         'A 110 km/h, 1000 kg',         20, 1000
         'A 95 km/h, 1200 kg',           5, 1200
         'A 110 km/h, 1200 kg',         20, 1200};

%% Simulaciones e índices
clear R
fprintf('\n%-11s %-29s %7s %9s %12s %10s\n', 'Método', 'Caso', 'SO (%)', 'ts (s)', 'Error final', 'Pendiente');
for q = 1:numel(ctrl)
    for c = 1:size(casos, 1)
        R(q, c) = simula(modelo, ctrl(q), casos{c, 2}, casos{c, 3});
        fprintf('%-11s %-29s %7.1f %9.1f %12.3f %5.2f km/h\n', ctrl(q).nombre, casos{c, 1}, ...
                R(q, c).SO, R(q, c).ts, R(q, c).ef, R(q, c).pend);
    end
end

%% Figura: PID-López en los tres primeros casos
colores = [0.145 0.490 0.878; 0.957 0.447 0.188; 0.000 0.722 0.580];
trazos  = {'-', '--', '-.'};
fig = figure('Position', [100 100 1000 420]);  theme(fig, 'light');
tl  = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact');
ax1 = nexttile(tl);  hold(ax1, 'on');  grid(ax1, 'on');
ax2 = nexttile(tl);  hold(ax2, 'on');  grid(ax2, 'on');
for c = 1:3
    est = {trazos{c}, 'Color', colores(c, :), 'LineWidth', 1.5, 'DisplayName', casos{c, 1}};
    plot(ax1, R(1, c).t, (R(1, c).v - 90) / casos{c, 2}, est{:});
    plot(ax2, R(1, c).t, R(1, c).v - (90 + casos{c, 2}), est{:});
end
xlim(ax1, [0 30]);     title(ax1, 'Escalón de referencia (normalizado)');
xlim(ax2, [345 430]);  title(ax2, 'Bajada de 5°');
xlabel(ax1, 'Tiempo (s)');  ylabel(ax1, '\Deltav / escalón');
xlabel(ax2, 'Tiempo (s)');  ylabel(ax2, 'Desviación (km/h)');
lg = legend(ax1, 'Orientation', 'horizontal');  lg.Layout.Tile = 'south';
if exportar, exportgraphics(fig, 'Informe/figuras/robustez.png', 'Resolution', 300); end

%% ===== FUNCIONES LOCALES =====
function r = simula(modelo, s, escalon, M)
    in = Simulink.SimulationInput(modelo);
    in = in.setModelParameter('StopTime', '500', 'MaxStep', '0.05');
    in = in.setBlockParameter([modelo '/Manual Switch'],  'sw', '1');    % sin viento
    in = in.setBlockParameter([modelo '/Manual Switch1'], 'sw', '0');    % pendiente del perfil
    in = in.setBlockParameter([modelo '/Manual Switch2'], 'sw', '1');    % referencia constante
    in = in.setBlockParameter([modelo '/Constant3'], 'Value', num2str(escalon));
    in = in.setBlockParameter([modelo '/Coche'], 'M', num2str(M));
    in = in.setVariable('Kp', s.Kp);  in = in.setVariable('Ti', s.Ti);
    in = in.setVariable('Td', s.Td);  in = in.setVariable('beta', s.beta);
    o  = sim(in);

    r.t = o.v.Time;  r.v = squeeze(o.v.Data);
    vf  = 90 + escalon;
    antes = r.t < 340;                                             % antes de la pendiente
    r.SO  = 100 * (max(r.v(antes)) - vf) / escalon;
    r.ts  = r.t(find(abs(r.v(antes) - vf) > 0.02 * escalon, 1, 'last'));
    r.ef  = vf - interp1(r.t, r.v, 340);
    r.pend = max(abs(r.v(r.t > 345) - vf));
end
