clear; clc; close all
load('../identification/params_identified.mat')

wc = 3000;  Kp = L*wc;  Ki = R*wc;
Ts = 1e-4;  Umax = 12;  i_ref = 4;
t = 0:Ts:0.01;  N = numel(t);

for aw = [0 1]                  % 0 - без anti-windup, 1 - с ним
    i = 0;  integ = 0;
    I = zeros(1,N);  U = zeros(1,N);
    for k = 1:N
        e = i_ref - i;
        u_raw = Kp*e + integ;
        u = min(max(u_raw, -Umax), Umax);
        integ = integ + Ki*Ts*e + aw*(u - u_raw)*Ts*Ki/Kp;
        I(k) = i;  U(k) = u;
        i = i + Ts/L*(u - R*i);     % модель объекта (метод Эйлера)
    end
    subplot(2,1,1); plot(t*1000, I); hold on
    subplot(2,1,2); plot(t*1000, U); hold on
end
subplot(2,1,1); grid on; ylabel('i, А')
legend('без anti-windup', 'с anti-windup')
subplot(2,1,2); grid on; ylabel('u, В'); xlabel('t, мс')

print('../results/current_loop.png', '-dpng', '-r150')