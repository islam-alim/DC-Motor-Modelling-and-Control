clear; clc; close all
load('../identification/params_identified.mat')

Ts = 1e-4;  Umax = 12;  Imax = 6;
wci = 1000;  Kpi = L*wci;  Kii = R*wci;     % контур тока, 10 кГц
wcw = 100;   Kpw = J*wcw/K;  Kiw = Kpw*wcw/4;  % контур скорости, 1 кГц

t = 0:Ts:0.6;  N = numel(t);
W = zeros(1,N); TH = zeros(1,N); I = W;
i = 0; w = 0; int_i = 0; int_w = 0; i_ref = 0;
th = 0;

for k = 1:N
    th_ref = 2*pi;                          % один оборот
    Kp_th = 10;  Wmax = 150;
    w_ref = min(max(Kp_th*(th_ref - th), -Wmax), Wmax);
    ML = 0.05*(t(k) >= 0.3);            % нагрузка с 0,3 с

    if mod(k-1, 10) == 0                % регулятор скорости
        raw = int_w - Kpw*w;            % П-часть только по измерению
        i_ref = min(max(raw, -Imax), Imax);
        int_w = int_w + Kiw*10*Ts*(w_ref - w) + (i_ref - raw)*10*Ts*Kiw/Kpw;
    end

    e = i_ref - i;                      % регулятор тока
    raw = Kpi*e + int_i;
    u = min(max(raw, -Umax), Umax);
    int_i = int_i + Kii*Ts*e + (u - raw)*Ts*Kii/Kpi;

    W(k) = w;  I(k) = i; TH(k) = th;
    di = (u - R*i - K*w)/L;             % двигатель
    dw = (K*i - b*w - ML)/J;
    i = i + Ts*di;  w = w + Ts*dw;
    th = th + Ts*w;
end

subplot(3,1,1); plot(t, TH, t, 2*pi*ones(size(t)), '--'); grid on; ylabel('\theta, рад')
subplot(3,1,2); plot(t, W); grid on; ylabel('\omega, рад/с')
subplot(3,1,3); plot(t, I); grid on; ylabel('i, А'); xlabel('t, с')

fprintf('Перерегулирование: %.1f %%\n', max(0, max(TH)/(2*pi) - 1)*100)

print('../results/position_loop.png', '-dpng', '-r150')