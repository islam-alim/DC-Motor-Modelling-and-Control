clear; clc
load('../identification/params_identified.mat')

wc = 1000;
Kp = L*wc
Ki = R*wc

G = tf(1, [L R]);
C = pid(Kp, Ki);
T = feedback(C*G, 1);      % ток / задание
S_u = feedback(C, G);      % напряжение / задание

figure
subplot(2,1,1); step(T);   grid on; title('Ток при задании 1 А')
subplot(2,1,2); step(S_u); grid on; title('Напряжение, В')
stepinfo(T)