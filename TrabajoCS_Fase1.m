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

%% ===== FUNCIONES LOCALES =====
function tc = cruce(t, y, nivel)
    % Devuelve el instante en que y cruza 'nivel' por primera vez.
    k = find(y >= nivel, 1, 'first');      % primera muestra por encima
    % Interpolación lineal entre la muestra k-1 (por debajo) y k (por encima)
    tc = t(k-1) + (nivel - y(k-1)) * (t(k) - t(k-1)) / (y(k) - y(k-1));
end