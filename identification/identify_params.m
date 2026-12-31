clear; clc
d = readtable('../data/ident.csv');
Ts = 1e-3;
u = d.u_V;  i = d.i_A;
theta = d.enc_counts * 2*pi/4000;

% Величины на интервалах [k, k+1]
w    = diff(theta)/Ts;              % скорость
i_m  = (i(1:end-1) + i(2:end))/2;   % средний ток
di   = diff(i)/Ts;                  % производная тока
u_k  = u(1:end-1);                  % напряжение
s_i  = sign(i_m);                   % для падения на драйвере

% Один и тот же фильтр для всех слагаемых
[bf, af] = butter(2, 40/(1/Ts/2));  % срез 40 Гц
f = @(x) filtfilt(bf, af, x);

% Электрическое уравнение: u = R*i + L*di/dt + K*w + Vd*sign(i)
Phi = [f(i_m), f(di), f(w), f(s_i)];
y   = f(u_k);
theta_e = Phi \ y;
R = theta_e(1), L = theta_e(2), K = theta_e(3), Vd = theta_e(4)

% Механическое уравнение: K*i = J*dw/dt + b*w + Tc*sign(w)
dw  = diff(w)/Ts;                   % ускорение
w_m = (w(1:end-1) + w(2:end))/2;    % скорость в тот же момент
i_s = i(2:end-1);                   % ток в тот же момент
s_w = sign(w_m);

Phi_m = [f(dw), f(w_m), f(s_w)];
y_m   = K * f(i_s);
theta_m = Phi_m \ y_m;
J = theta_m(1), b = theta_m(2), Tc = theta_m(3)

save('params_identified.mat', 'R', 'L', 'K', 'Vd', 'J', 'b', 'Tc')