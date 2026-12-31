% Проверка модели на данных, не участвовавших в идентификации
clear; clc; close all
load('params_identified.mat')

d = readtable('../data/valid.csv');
Ts = 1e-3;
t = d.t_s;  u = d.u_V;  i = d.i_A;
theta = d.enc_counts * 2*pi/4000;
w = diff(theta)/Ts;                 % измеренная скорость

p = struct('R',R, 'L',L, 'K',K, 'J',J, 'b',b, 'Vd',Vd, 'Tc',Tc);
p0 = p;  p0.Vd = 0;  p0.Tc = 0;     % те же параметры без потерь

[i1, th1] = simulate(p,  u, Ts);
[i0, th0] = simulate(p0, u, Ts);
w1 = diff(th1)/Ts;                  % скорость считаем так же, как измеренную
w0 = diff(th0)/Ts;

fit = @(y, ym) 100*(1 - norm(y - ym)/norm(y - mean(y)));
fprintf('Fit, %%        ток     скорость\n')
fprintf('с потерями   %6.1f   %6.1f\n', fit(i, i1), fit(w, w1))
fprintf('без потерь   %6.1f   %6.1f\n', fit(i, i0), fit(w, w0))

figure
subplot(2,1,1); plot(t, i, t, i1, '--'); grid on
ylabel('i, А'); legend('измерение', 'модель')
subplot(2,1,2); plot(t(1:end-1), w, t(1:end-1), w1, '--'); grid on
ylabel('\omega, рад/с'); xlabel('t, с')

if ~exist('../results', 'dir'), mkdir('../results'); end
print('../results/validation.png', '-dpng', '-r150')

function [i, th] = simulate(p, u, Ts)
% Интегрирование методом Рунге-Кутты 4-го порядка
    N = numel(u);  i = zeros(N,1);  th = zeros(N,1);
    x = [0; 0; 0];  h = Ts/10;
    for k = 1:N
        i(k) = x(1);  th(k) = x(3);
        for s = 1:10
            k1 = ode(x, u(k), p);
            k2 = ode(x + h/2*k1, u(k), p);
            k3 = ode(x + h/2*k2, u(k), p);
            k4 = ode(x + h*k3, u(k), p);
            x = x + h/6*(k1 + 2*k2 + 2*k3 + k4);
        end
    end
end

function dx = ode(x, u, p)
% tanh - сглаженный sign, чтобы расчёт не "дребезжал" около нуля
    di = (u - p.R*x(1) - p.K*x(2) - p.Vd*tanh(x(1)/0.05)) / p.L;
    dw = (p.K*x(1) - p.b*x(2) - p.Tc*tanh(x(2)/0.5)) / p.J;
    dx = [di; dw; x(2)];
end
