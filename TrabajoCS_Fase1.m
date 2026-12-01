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