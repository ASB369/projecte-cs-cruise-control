%% ETAPA 4 - Tareas 4.3 y 4.4: comparación de las sintonías (ZN, López y uSORT2)
% Cuatro figuras: PI y PID, sobre el modelo lineal y sobre el coche no lineal.
% No modifica los .slx: la posición de los Manual Switch se cambia solo para cada simulación.

if ~exist('sint', 'var') || numel(sint) < 6
    Etapa4_Sintonias;
end

m_lin = 'SysLineal_Fase1';
m_nl  = 'SysTrabajoCS_Fase1';
load_system(m_nl);
exportar = false;   % true: guarda las figuras en Informe/figuras

%% Simulaciones
clear R
for q = 1:numel(sint)
    Kp = sint(q).Kp;  Ti = sint(q).Ti;  Td = sint(q).Td;  beta = sint(q).beta;

    tf = 100;                                   % referencia en 5 s, perturbación en 50 s
    R(q).lin = sim(m_lin);

    tf = 800;                                   % perfil de velocidad, sin viento ni pendiente
    R(q).vel = sim(ensayo(m_nl, tf, '1', '1', '0'));
    R(q).pen = sim(ensayo(m_nl, tf, '1', '0', '1'));   % referencia fija, bajada de 5 grados
end

%% Índices (perfil de velocidad) y desviación con la pendiente
final = @(s) s.Data(end);
fprintf('\n%-11s %12s %9s %10s %14s\n', 'Método', 'Seguimiento', 'Consumo', 'Suavidad', 'Desv. pend.');
for q = 1:numel(sint)
    v = squeeze(R(q).pen.v.Data);
    fprintf('%-11s %12.1f %9.1f %10.1f %9.2f km/h\n', sint(q).nombre, final(R(q).vel.SpeedEvaluation), ...
            final(R(q).vel.Consum), final(R(q).vel.Smoothness), max(abs(v(R(q).pen.v.Time > 300) - 90)));
end

%% Figuras
grupos = {[1 3 5], 'PI'; [2 4 6], 'PID'};
for g = 1:2
    idx = grupos{g, 1};  tipo = grupos{g, 2};

    fig = dibuja(R, sint, idx, 'lin', tipo);
    if exportar, exportgraphics(fig, ['Informe/figuras/comp_' tipo '_lineal.png'], 'Resolution', 300); end

    fig = dibuja(R, sint, idx, 'vel', tipo);
    if exportar, exportgraphics(fig, ['Informe/figuras/comp_' tipo '_nolineal.png'], 'Resolution', 300); end
end

%% ===== FUNCIONES LOCALES =====
function in = ensayo(modelo, tf, viento, pendiente, velocidad)
% Posición de cada Manual Switch: '1' = constante (0), '0' = perfil
    in = Simulink.SimulationInput(modelo);
    in = in.setModelParameter('StopTime', num2str(tf), 'MaxStep', '0.05');
    in = in.setBlockParameter([modelo '/Manual Switch'],  'sw', viento);
    in = in.setBlockParameter([modelo '/Manual Switch1'], 'sw', pendiente);
    in = in.setBlockParameter([modelo '/Manual Switch2'], 'sw', velocidad);
end

function fig = dibuja(R, sint, idx, caso, tipo)
% Salida y acción de control, con un color fijo por método. En el coche no lineal se
% añade un zoom del escalón de 20 km/h, porque en 800 s no se ven las diferencias.
    colores = [0.145 0.490 0.878; 0.957 0.447 0.188; 0.000 0.722 0.580];   % ZN, López, uSORT2
    trazos  = {'-', '--', '-.'};
    lineal  = strcmp(caso, 'lin');

    fig = figure('Position', [100 100 800 600 + 200*~lineal]);
    theme(fig, 'light');
    tl  = tiledlayout(fig, 2 + ~lineal, 1, 'TileSpacing', 'compact');
    ax1 = nexttile(tl);  hold(ax1, 'on');  grid(ax1, 'on');
    if ~lineal, axz = nexttile(tl);  hold(axz, 'on');  grid(axz, 'on');  end
    ax2 = nexttile(tl);  hold(ax2, 'on');  grid(ax2, 'on');

    o = R(idx(1)).(caso);
    if lineal, r = o.r_lin;  offset = 0;  else, r = o.vr;  offset = 90;  end
    plot(ax1, r.Time, offset + squeeze(r.Data), '-', 'Color', [0.5 0.5 0.5], 'DisplayName', 'Referencia');
    if ~lineal, plot(axz, r.Time, offset + squeeze(r.Data), '-', 'Color', [0.5 0.5 0.5]);  end

    for k = 1:numel(idx)
        o = R(idx(k)).(caso);
        if lineal, y = o.y_lin;  u = o.u_lin;  else, y = o.v;  u = o.u;  end
        est = {trazos{k}, 'Color', colores(k, :), 'LineWidth', 1.5, 'DisplayName', sint(idx(k)).nombre};
        plot(ax1, y.Time, squeeze(y.Data), est{:});
        if ~lineal, plot(axz, y.Time, squeeze(y.Data), est{:});  end
        plot(ax2, u.Time, squeeze(u.Data), est{:});
    end

    if lineal
        ylabel(ax1, '\Deltav (km/h)');  title(ax1, [tipo ' sobre el modelo lineal']);
    else
        ylabel(ax1, 'Velocidad (km/h)');  title(ax1, [tipo ' sobre el coche no lineal']);
    end
    ylabel(ax2, 'u');  xlabel(ax2, 'Tiempo (s)');
    lg = legend(ax1, 'Orientation', 'horizontal');  lg.Layout.Tile = 'south';
    xlim(ax1, [0 r.Time(end)]);
    if lineal
        linkaxes([ax1 ax2], 'x');
    else
        ylabel(axz, 'Velocidad (km/h)');  title(axz, 'Zoom: escalón de 20 km/h');
        title(ax2, 'Acción de control (mismo zoom)');
        linkaxes([axz ax2], 'x');  xlim(axz, [595 635]);
    end
end
