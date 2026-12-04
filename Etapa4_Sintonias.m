%% ETAPA 4 - Tarea 4.2: sintonías basadas en modelo (PI y PID)
% Reglas de ReglesSintoniaPID.pdf para control regulatorio, calculadas con el
% modelo ajustado a tau0 = 0.1 (K, T_aj, L_aj).

% Si todavía no existe el modelo ajustado, lo calcula (Etapa 1)
if ~exist('T_aj', 'var')
    TrabajoCS_Fase1;
end
tau0_aj = L_aj / T_aj;

% Cada fila de "sint" es un controlador: nombre, Kp, Ti, Td y beta
sint = struct('nombre', {}, 'Kp', {}, 'Ti', {}, 'Td', {}, 'beta', {});

%% Referencia: ZN (Etapa 2, con el modelo de Alfaro)
sint(1) = struct('nombre', 'PI-ZN',  'Kp', 0.9*T_alfaro/(K*L_alfaro), 'Ti', L_alfaro/0.3, 'Td', 0,            'beta', 1);
sint(2) = struct('nombre', 'PID-ZN', 'Kp', 1.2*T_alfaro/(K*L_alfaro), 'Ti', 2*L_alfaro,   'Td', 0.5*L_alfaro, 'beta', 1);

%% PI-López ITAE (diapositivas 24 y 25)  <-- EJEMPLO RESUELTO
a = 0.8590;  b = -0.9770;  c = 1.4837;  d = 0.6800;
Kp = a * tau0_aj^b / K;
Ti = c * tau0_aj^d * T_aj;
Td = 0;
beta = 1;
sint(3) = struct('nombre', 'PI-López', 'Kp', Kp, 'Ti', Ti, 'Td', Td, 'beta', beta);

%% PID-López ITAE (diapositivas 24 y 25, tabla PID)
a = 1.3570; b = -0.9470; c = 1.1876; d = 0.7380; e = 0.3810; f = 0.9950;
Kp = a * tau0_aj^b / K;
Ti = c * tau0_aj^d * T_aj;
Td = e * tau0_aj^f * T_aj;
beta = 1;
sint(4) = struct('nombre', 'PID-López', 'Kp', Kp, 'Ti', Ti, 'Td', Td, 'beta', beta);

%% PI-uSORT2, Ms = 2.0 (fórmulas: 37; constantes: 39, columna a = 0; beta: 40)
a0 =  0.265;  a1 = 0.603;  a2 = -0.971;   % Kp
b0 = -1.382;  b1 = 2.837;  b2 =  0.211;   % Ti
d0 =  0.658;  d1 = 0.578;  d2 =  0.372;   % beta
Kp = (a0 + a1 * tau0_aj^a2) / K;
Ti = (b0 + b1 * tau0_aj^b2) * T_aj;
Td = 0;
beta = d0 + d1 * tau0_aj^d2;
sint(5) = struct('nombre', 'PI-uSORT2', 'Kp', Kp, 'Ti', Ti, 'Td', Td, 'beta', beta);

%% PID-uSORT2, Ms = 2.0 (las mismas diapositivas, tablas PID)
a0 =  0.235;  a1 = 0.840;  a2 = -0.919;   % Kp
b0 = -0.198;  b1 = 1.291;  b2 =  0.485;   % Ti
c0 =  0.004;  c1 = 0.389;  c2 =  0.869;   % Td
d0 =  0.248;  d1 = 0.571;  d2 =  0.362;   % beta
Kp = (a0 + a1 * tau0_aj^a2) / K;
Ti = (b0 + b1 * tau0_aj^b2) * T_aj;
Td = (c0 + c1 * tau0_aj^c2) * T_aj;
beta = d0 + d1 * tau0_aj^d2;
sint(6) = struct('nombre', 'PID-uSORT2', 'Kp', Kp, 'Ti', Ti, 'Td', Td, 'beta', beta);

%% Tabla de resultados (se saltan las sintonías que aún tienen un NaN)
% Ms = máximo de |1/(1 + C·G)|, con el modelo ajustado: cuanto más alto, menos robusto.
fprintf('\n%-11s %8s %8s %8s %7s %6s\n', 'Método', 'Kp', 'Ti (s)', 'Td (s)', 'beta', 'Ms');
for s = sint
    if any(isnan([s.Kp s.Ti s.Td s.beta]))
        fprintf('%-11s   (pendiente)\n', s.nombre);
        continue
    end
    fprintf('%-11s %8.4f %8.3f %8.3f %7.3f %6.2f\n', s.nombre, s.Kp, s.Ti, s.Td, s.beta, ...
            calc_Ms(s, K, T_aj, L_aj));
end

%% ===== FUNCIONES LOCALES =====
function Ms = calc_Ms(s, K, T, L)
% Sensibilidad máxima del lazo con el PID2GdL (filtro derivativo de 0.1·Td)
    jw = 1i * logspace(-3, 2, 20000);
    C  = s.Kp * (1 + 1./(s.Ti*jw) + s.Td*jw ./ (0.1*s.Td*jw + 1));
    G  = K * exp(-L*jw) ./ (T*jw + 1);
    Ms = max(abs(1 ./ (1 + C.*G)));
end
