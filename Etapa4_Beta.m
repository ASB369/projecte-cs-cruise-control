%% ETAPA 4 - Tarea 4.5: elección de beta para López y uSORT2
% 1) Barrido de beta sobre el coche no lineal (perfil de velocidad, sin viento ni pendiente).
% 2) Comparación de los cuatro controladores, cada uno con la beta escogida.
% beta solo cambia la respuesta a la referencia: la pendiente y el viento no dependen de ella.

if ~exist('sint', 'var') || numel(sint) < 6
    Etapa4_Sintonias;
end

modelo   = 'SysTrabajoCS_Fase1';
load_system(modelo);
exportar = false;                         % true: guarda las figuras en Informe/figuras
betas    = [0.2 0.35 0.5 0.65 0.8 1];

% <-- CAMBIAR después de ver el barrido: PI-López, PID-López, PI-uSORT2, PID-uSORT2
beta_sel = [0.5 0.5 0.5 0.5];             % provisional: la misma para los cuatro

%% 1) Barrido de beta
tf = 800;
clear B
for q = 3:6
    for k = 1:numel(betas)
        B(q, k) = simula(modelo, sint(q), betas(k), tf);
    end
end

fprintf('\n%-11s %5s %9s %12s %9s %9s\n', 'Método', 'beta', 'SO (%)', 'Seguimiento', 'Consumo', 'Suavidad');
for q = 3:6
    for k = 1:numel(betas)
        fprintf('%-11s %5.2f %9.1f %12.1f %9.1f %9.1f\n', sint(q).nombre, betas(k), ...
                B(q, k).SO, B(q, k).seg, B(q, k).con, B(q, k).sua);
    end
end

fig = dibuja_barrido(B([4 6], :), sint([4 6]), betas);
if exportar, exportgraphics(fig, 'Informe/figuras/barrido_beta_PID.png', 'Resolution', 300); end
fig = dibuja_barrido(B([3 5], :), sint([3 5]), betas);
if exportar, exportgraphics(fig, 'Informe/figuras/barrido_beta_PI.png', 'Resolution', 300); end

%% 2) Los cuatro controladores, cada uno con su beta
if ~any(isnan(beta_sel))
    fig = figure('Position', [100 100 800 450]);  theme(fig, 'light');
    ax  = axes(fig);  hold(ax, 'on');  grid(ax, 'on');
    colores = [0.957 0.447 0.188; 0.957 0.447 0.188; 0.000 0.722 0.580; 0.000 0.722 0.580];  % López, uSORT2
    trazos  = {'--', '-', '--', '-'};                                                        % PI, PID
    fprintf('\n%-11s %5s %9s %12s %9s %9s\n', 'Método', 'beta', 'SO (%)', 'Seguimiento', 'Consumo', 'Suavidad');
    for k = 1:4
        c = simula(modelo, sint(k + 2), beta_sel(k), tf);
        if k == 1, plot(ax, c.t, c.r, '-', 'Color', [0.5 0.5 0.5], 'DisplayName', 'Referencia'); end
        plot(ax, c.t, c.v, trazos{k}, 'Color', colores(k, :), 'LineWidth', 1.5, ...
             'DisplayName', sprintf('%s (\\beta = %.2f)', sint(k + 2).nombre, beta_sel(k)));
        fprintf('%-11s %5.2f %9.1f %12.1f %9.1f %9.1f\n', sint(k + 2).nombre, beta_sel(k), c.SO, c.seg, c.con, c.sua);
    end
    xlim(ax, [595 635]);  xlabel(ax, 'Tiempo (s)');  ylabel(ax, 'Velocidad (km/h)');
    title(ax, 'Escalón de 20 km/h: cada método con su \beta');
    legend(ax, 'Location', 'southeast');
    if exportar, exportgraphics(fig, 'Informe/figuras/comp_final_beta.png', 'Resolution', 300); end
end

%% ===== FUNCIONES LOCALES =====
function c = simula(modelo, s, beta, tf)
% Simula el coche con el perfil de velocidad y devuelve la respuesta y los índices
    in = Simulink.SimulationInput(modelo);
    in = in.setModelParameter('StopTime', num2str(tf), 'MaxStep', '0.05');
    in = in.setBlockParameter([modelo '/Manual Switch'],  'sw', '1');   % sin viento
    in = in.setBlockParameter([modelo '/Manual Switch1'], 'sw', '1');   % sin pendiente
    in = in.setBlockParameter([modelo '/Manual Switch2'], 'sw', '0');   % perfil de velocidad
    in = in.setVariable('Kp', s.Kp);  in = in.setVariable('Ti', s.Ti);
    in = in.setVariable('Td', s.Td);  in = in.setVariable('beta', beta);
    o  = sim(in);

    c.t = o.v.Time;   c.v = squeeze(o.v.Data);
    c.r = 90 + interp1(o.vr.Time, squeeze(o.vr.Data), c.t);
    c.seg = o.SpeedEvaluation.Data(end);
    c.con = o.Consum.Data(end);
    c.sua = o.Smoothness.Data(end);
    c.SO  = 100 * (max(c.v(c.t > 600 & c.t < 700)) - 100) / 20;   % escalón de 80 a 100 km/h
end

function fig = dibuja_barrido(B, s, betas)
% Dos paneles paralelos con el escalón de 20 km/h. Azul claro = beta baja, azul oscuro = beta alta.
    rampa = [0.518 0.725 0.953; 0.318 0.612 0.929; 0.145 0.490 0.878; 0.106 0.392 0.745; 0.055 0.239 0.494];
    col   = interp1(linspace(0, 1, 5), rampa, linspace(0, 1, numel(betas)));

    fig = figure('Position', [100 100 1100 450]);  theme(fig, 'light');
    tl  = tiledlayout(fig, 1, 2, 'TileSpacing', 'compact');
    for p = 1:2
        ax(p) = nexttile(tl);  hold(ax(p), 'on');  grid(ax(p), 'on'); %#ok<AGROW>
        plot(ax(p), B(p, 1).t, B(p, 1).r, '-', 'Color', [0.5 0.5 0.5], 'DisplayName', 'Referencia');
        for k = 1:numel(betas)
            plot(ax(p), B(p, k).t, B(p, k).v, 'Color', col(k, :), 'LineWidth', 1.5, ...
                 'DisplayName', sprintf('\\beta = %.2f', betas(k)));
        end
        title(ax(p), s(p).nombre);  xlabel(ax(p), 'Tiempo (s)');
    end
    ylabel(ax(1), 'Velocidad (km/h)');
    linkaxes(ax, 'xy');  xlim(ax(1), [598 625]);  ylim(ax(1), [78 112]);
    lg = legend(ax(2), 'Orientation', 'horizontal');  lg.Layout.Tile = 'south';
end
