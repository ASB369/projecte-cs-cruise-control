%% ETAPA 1 - ganancia estática K

IdentTest;  % ejecuta la simulación y crea VelCoche y Control

t = VelCoche.Time;
y = squeeze(VelCoche.Data);
u = squeeze(Control.Data);

t_escalon = 10;  % instante en el que entra el escalón (s)

% --- Valores iniciales: media de todo lo que hay ANTES del escalón
idx_ini = t < t_escalon;  %vector logico: 1 donde t<10, 0 donde no

y_inicial = mean(y(idx_ini));
u_inicial = mean(u(idx_ini));


% --- Valores finales: media del ultimo tramo, ya estabilizado
idx_final = t >= 95;
y_final = mean(y(idx_final));
u_final = mean(u(idx_final));

% --- Incrementos y ganancia
Dy = y_final - y_inicial;
Du = u_final - u_inicial;
K = Dy / Du;

fprintf('y_inicial = %.4f km/h\n', y_inicial);
fprintf('y_final   = %.4f km/h\n', y_final);
fprintf('Delta y   = %.4f km/h\n', Dy);
fprintf('Delta u   = %.4f\n', Du);
fprintf('K         = %.4f (km/h)/u\n', K);

%% T y L con métodos de dos puntos

% Solo lo que pasa DESPUÉS del escalón, con el tiempo relativo al escalón
idx_post = t >= t_escalon;
tp = t(idx_post) - t_escalon; % ahora t = 0 es el instante del escalon
yp = y(idx_post);

%Atajo: instante en el que se llega a la fracción p del cambio
tiempo_al = @(p) cruce(tp, yp, y_inicial + p * Dy);

% --- Método de Smith (28.3 %  y 63.2 %)
t28_3 = tiempo_al(0.283);
t63_2 = tiempo_al(0.632);
T_smith = 1.5 * (t63_2 - t28_3);
L_smith = t63_2 - T_smith;

% --- Método ALFARO (25 % y 75 %)
t25 = tiempo_al(0.25);
t75 = tiempo_al(0.75);
T_alfaro = 0.9102 * (t75 - t25);
L_alfaro = 1.262 * t25 + (1 - 1.262) * t75;

% --- BRÖIDA (28 % y 40 %)
t28 = tiempo_al(0.28);
t40 = tiempo_al(0.40);
T_broida = 5.5 * (t40 - t28);
L_broida = 2.8 * t28 + (1 - 2.8) * t40;

fprintf('\n--- Métodos de dos puntos ---\n');
fprintf('Smith : T = %.3f s   L = %.3f s   tau0 = %.3f\n', T_smith, L_smith, L_smith/T_smith);
fprintf('ALFARO: T = %.3f s   L = %.3f s   tau0 = %.3f\n', T_alfaro, L_alfaro, L_alfaro/T_alfaro);
fprintf('BRÖIDA: T = %.3f s   L = %.3f s   tau0 = %.3f\n', T_broida, L_broida, L_broida/T_broida);

%% Comprobación visual: puntos de los tres métodos sobre la curva
% Cada método: porcentajes (p), instantes medidos, color y marcador propios
metodos = struct( ...
    'nombre',   {'Smith (28.3 % y 63.2 %)', 'Alfaro (25 % y 75 %)', 'Bröida (28 % y 40 %)'}, ...
    'p',        {[0.283 0.632],             [0.25 0.75],            [0.28 0.40]}, ...
    'tiempos',  {[t28_3 t63_2],             [t25 t75],              [t28 t40]}, ...
    'color',    {[0.85 0.33 0.10],          [0.47 0.67 0.19],       [0.49 0.18 0.56]}, ...
    'marcador', {'o',                       's',                    '^'}, ...
    'tamano',   {12,                        8,                      7});   % Smith más grande: su 28.3 % casi coincide con el 28 % de Bröida

figure;
plot(tp, yp, 'Color', [0.2 0.2 0.2], 'LineWidth', 1.2, 'DisplayName', 'Respuesta real');
hold on; grid on;
for m = 1:numel(metodos)
    niveles = y_inicial + metodos(m).p * Dy;     % niveles de velocidad de cada punto
    % Líneas verticales finas en el color del método (sin entrada en la leyenda)
    for i = 1:2
        xline(metodos(m).tiempos(i), ':', 'Color', metodos(m).color, ...
              'HandleVisibility', 'off');
    end
    % Los dos puntos del método
    plot(metodos(m).tiempos, niveles, metodos(m).marcador, ...
         'MarkerSize', metodos(m).tamano, 'MarkerEdgeColor', 'k', ...
         'MarkerFaceColor', metodos(m).color, 'DisplayName', metodos(m).nombre);
end
xlabel('Tiempo desde el escalón (s)'); ylabel('Velocidad (km/h)');
title('Puntos de los métodos de dos puntos');
legend('Location', 'southeast');
xlim([0 30]);

%% Validacion de los modelos con el IAE

%Respuesta de un POMTM ante el mismo escalón (tiempo relativo al escalon)
pomtm = @(T, L) y_inicial + K * Du * (1- exp(-(tp - L) / T)) .* (tp >= L);

% Modelos identificados mediante los parámetros de cada método
ym_smith = pomtm(T_smith, L_smith);
ym_alfaro = pomtm(T_alfaro, L_alfaro);
ym_broida = pomtm(T_broida, L_broida);

% Cálculo del IAE de cada modelo respecto a la respuesta real
iae_smith = trapz(tp, abs(yp - ym_smith));
iae_alfaro = trapz(tp, abs(yp - ym_alfaro));
iae_broida = trapz(tp, abs(yp - ym_broida));

fprintf('\n--- IAE de cada modelo ---\n');
fprintf('Smith : IAE = %.3f\n', iae_smith);
fprintf('Alfaro: IAE = %.3f\n', iae_alfaro);
fprintf('Bröida: IAE = %.3f\n', iae_broida);

%% Gráfico: respuesta real frente a los tres modelos POMTM
% Mismos colores que en la figura de los puntos de los métodos
modelos = struct( ...
    'nombre', {'Smith',              'Alfaro',            'Bröida'}, ...
    'ym',     {ym_smith,             ym_alfaro,           ym_broida}, ...
    'iae',    {iae_smith,            iae_alfaro,          iae_broida}, ...
    'color',  {metodos(1).color,     metodos(2).color,    metodos(3).color}, ...
    'estilo', {'--',                 '-.',                ':'});   % estilos distintos: las curvas casi se solapan

fig_modelos = figure('Position', [100 100 800 650]);
tl = tiledlayout(fig_modelos, 2, 1, 'TileSpacing', 'compact');

% --- Panel superior: respuesta completa
ax1 = nexttile(tl);
plot(ax1, tp, yp, 'Color', [0.2 0.2 0.2], 'LineWidth', 2, 'DisplayName', 'Respuesta real');
hold(ax1, 'on'); grid(ax1, 'on');
for m = 1:numel(modelos)
    plot(ax1, tp, modelos(m).ym, modelos(m).estilo, 'Color', modelos(m).color, ...
         'LineWidth', 1.5, ...
         'DisplayName', sprintf('%s (IAE = %.2f)', modelos(m).nombre, modelos(m).iae));
end
ylabel(ax1, 'Velocidad (km/h)');
title(ax1, 'Respuesta real y modelos POMTM ante el escalón \Deltau = 0.1');
legend(ax1, 'Location', 'southeast');
xlim(ax1, [0 tp(end)]);

% --- Panel inferior: error de cada modelo (zoom donde están las diferencias)
ax2 = nexttile(tl);
yline(ax2, 0, 'k-', 'HandleVisibility', 'off');
hold(ax2, 'on'); grid(ax2, 'on');
for m = 1:numel(modelos)
    plot(ax2, tp, yp - modelos(m).ym, modelos(m).estilo, 'Color', modelos(m).color, ...
         'LineWidth', 1.5, 'DisplayName', modelos(m).nombre);
end
xlabel(ax2, 'Tiempo desde el escalón (s)');
ylabel(ax2, 'y_{real} - y_{modelo} (km/h)');
title(ax2, 'Error de cada modelo (primeros 30 s)');
legend(ax2, 'Location', 'northeast');
xlim(ax2, [0 30]);

%% ¿Basta un POMTM? Comparación con un SOMTM
% Modelo de segundo orden sobreamortiguado con retardo:
%   G(s) = K e^(-L s) / ((T1 s + 1)(T2 s + 1))
% Respuesta al escalón (polos distintos), con t' = t - L >= 0:
%   y = y_ini + K Du [1 - (T1 e^(-t'/T1) - T2 e^(-t'/T2)) / (T1 - T2)]
somtm = @(T1, T2, L) y_inicial + K * Du * ...
    (1 - (T1 * exp(-max(tp - L, 0) / T1) - T2 * exp(-max(tp - L, 0) / T2)) / (T1 - T2));

% --- Método de tres puntos de Stark (15 %, 45 % y 75 %)
t15 = tiempo_al(0.15);
t45 = tiempo_al(0.45);
% t75 ya está calculado (Alfaro)
x_st    = (t45 - t15) / (t75 - t15);
zeta_st = (0.0805 - 5.547 * (0.475 - x_st)^2) / (x_st - 0.356);
if zeta_st <= 1
    f2 = 0.708 * 2.811^zeta_st;
else
    f2 = 2.6 * zeta_st - 0.6;
end
wn_st = f2 / (t75 - t15);
f3    = 0.922 * 1.66^zeta_st;
L_st  = t45 - f3 / wn_st;
T1_st = (zeta_st + sqrt(zeta_st^2 - 1)) / wn_st;   % zeta > 1: dos polos reales
T2_st = (zeta_st - sqrt(zeta_st^2 - 1)) / wn_st;

ym_stark  = somtm(T1_st, T2_st, L_st);
iae_stark = trapz(tp, abs(yp - ym_stark));

% --- Referencia: el mejor POMTM y el mejor SOMTM posibles (mínimo IAE)
%     Sirven para comparar las dos estructuras de modelo en igualdad de condiciones.
iae_de = @(ym) trapz(tp, abs(yp - ym));
p_pomtm = fminsearch(@(p) iae_de(pomtm(p(1), p(2))),       [T_alfaro L_alfaro]);
p_somtm = fminsearch(@(p) iae_de(somtm(p(1), p(2), p(3))), [T1_st T2_st L_st]);
iae_pomtm_opt = iae_de(pomtm(p_pomtm(1), p_pomtm(2)));
iae_somtm_opt = iae_de(somtm(p_somtm(1), p_somtm(2), p_somtm(3)));

fprintf('\n--- POMTM frente a SOMTM ---\n');
fprintf('Stark (SOMTM): zeta = %.3f  T1 = %.3f s  T2 = %.3f s  L = %.3f s  IAE = %.3f\n', ...
        zeta_st, T1_st, T2_st, L_st, iae_stark);
fprintf('POMTM óptimo : T = %.3f s  L = %.3f s  IAE = %.3f\n', p_pomtm, iae_pomtm_opt);
fprintf('SOMTM óptimo : T1 = %.3f s  T2 = %.3f s  L = %.3f s  IAE = %.3f\n', p_somtm, iae_somtm_opt);
fprintf('Error máximo: Alfaro = %.3f km/h   Stark = %.3f km/h\n', ...
        max(abs(yp - ym_alfaro)), max(abs(yp - ym_stark)));

% --- Gráfico: error del POMTM escogido frente al SOMTM
fig_somtm = figure('Position', [100 100 800 350]);
yline(0, 'k-', 'HandleVisibility', 'off');
hold on; grid on;
plot(tp, yp - ym_alfaro, '-.', 'Color', metodos(2).color, 'LineWidth', 1.5, ...
     'DisplayName', sprintf('POMTM Alfaro (IAE = %.2f)', iae_alfaro));
plot(tp, yp - ym_stark, '-', 'Color', [0 0.45 0.74], 'LineWidth', 1.5, ...
     'DisplayName', sprintf('SOMTM Stark (IAE = %.2f)', iae_stark));
xlabel('Tiempo desde el escalón (s)');
ylabel('y_{real} - y_{modelo} (km/h)');
title('Error del POMTM escogido y de un SOMTM');
legend('Location', 'northeast');
xlim([0 tp(end)]);

%% Modelo ajustado a tau0 = 0.1 (para López, Rovira y uSORT)
% López, Rovira y uSORT solo son válidas para tau0 >= 0.1, y Alfaro da 0.091.
% Se busca el POMTM de IAE mínimo con la restricción L = 0.1·T (una sola incógnita: T).
tau0_min = 0.1;
iae_tau  = @(T) iae_de(pomtm(T, tau0_min * T));
T_aj  = fminsearch(iae_tau, T_alfaro);
L_aj  = tau0_min * T_aj;
iae_aj = iae_tau(T_aj);

% Ajustes "a mano", para comparar
iae_subirL = iae_de(pomtm(T_alfaro, tau0_min * T_alfaro));   % se mantiene T y se sube L
iae_bajarT = iae_de(pomtm(L_alfaro / tau0_min, L_alfaro));   % se mantiene L y se baja T

fprintf('\n--- Modelo ajustado a tau0 = %.1f ---\n', tau0_min);
fprintf('Óptimo     : T = %.3f s  L = %.3f s  IAE = %.3f (+%.0f %% respecto a Alfaro)\n', ...
        T_aj, L_aj, iae_aj, 100 * (iae_aj / iae_alfaro - 1));
fprintf('Subir L    : T = %.3f s  L = %.3f s  IAE = %.3f\n', T_alfaro, tau0_min * T_alfaro, iae_subirL);
fprintf('Bajar T    : T = %.3f s  L = %.3f s  IAE = %.3f\n', L_alfaro / tau0_min, L_alfaro, iae_bajarT);

%% CONTROLADOR FINAL - PID de López (ITAE) con ajuste manual: Ti +20 % y beta = 0.35
Kp   = 1.3570 * tau0_min^(-0.9470) / K;
Ti   = 1.2 * 1.1876 * tau0_min^0.7380 * T_aj;   % +20 %: menos sobreoscilación, sobre todo con carga
Td   = 0.3810 * tau0_min^0.9950 * T_aj;
beta = 0.35;

%% Simulación del coche con los perfiles de velocidad, viento y pendiente
tf = 800;                                    % duración de la simulación (s)
modelo_f1 = 'SysTrabajoCS_Fase1';
load_system(modelo_f1);
sim_f1 = Simulink.SimulationInput(modelo_f1);
sim_f1 = sim_f1.setModelParameter('StopTime', num2str(tf), 'MaxStep', '0.05');
for interruptor = ["Manual Switch", "Manual Switch1", "Manual Switch2"]
    sim_f1 = sim_f1.setBlockParameter(char(modelo_f1 + "/" + interruptor), 'sw', '0');   % '0' = perfil
end

fig_final = figure;  theme(fig_final, 'light');
sim(sim_f1);                                 % sin variable de salida: plotCar usa "ans"
plotCar;
fprintf('\nControlador final: Kp = %.3f  Ti = %.2f s  Td = %.2f s  beta = %.2f\n', Kp, Ti, Td, beta);

%% ===== FUNCIONES LOCALES =====
function tc = cruce(t, y, nivel)
    % Devuelve el instante en que y cruza 'nivel' por primera vez.
    k = find(y >= nivel, 1, 'first');      % primera muestra por encima
    % Interpolación lineal entre la muestra k-1 (por debajo) y k (por encima)
    tc = t(k-1) + (nivel - y(k-1)) * (t(k) - t(k-1)) / (y(k) - y(k-1));
end