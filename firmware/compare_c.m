% Сравнение C-реализации с MATLAB. Запускать из папки firmware.
clear; clc; close all
gcc = 'gcc';
loc = getenv('MW_MINGW64_LOC');     % MinGW, установленный через MATLAB
if ~isempty(loc), gcc = ['"' fullfile(loc, 'bin', 'gcc') '"']; end

assert(system([gcc ' pi.c test_pi.c -o test_pi']) == 0, 'Ошибка компиляции')
if ispc, exe = 'test_pi.exe'; else, exe = './test_pi'; end
[status, txt] = system(exe);
assert(status == 0, 'Ошибка запуска')
C = reshape(sscanf(txt, '%f,%f'), 2, []).';

% Эталон в MATLAB
R = 2.1656; L = 0.0025; Ts = 1e-4; wc = 3000;
Kp = L*wc; Ki = R*wc; i = 0; integ = 0;
M = zeros(101, 2);
for k = 1:101
    e = 4 - i;
    u_raw = Kp*e + integ;
    u = min(max(u_raw, -12), 12);
    integ = integ + Ki*Ts*e + (u - u_raw)*Ts*Ki/Kp;
    M(k,:) = [i u];
    i = i + Ts/L*(u - R*i);
end

fprintf('Макс. расхождение: ток %.2g А, напряжение %.2g В\n', max(abs(C - M)))
