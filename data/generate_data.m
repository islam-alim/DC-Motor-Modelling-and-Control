function generate_data()
% Синтез "экспериментальных" данных двигателя постоянного тока.
% Запуск из любой папки: generate_data
% Файлы CSV и PNG сохраняются рядом с этим скриптом.
    out = fileparts(mfilename('fullpath'));
    if exist('OCTAVE_VERSION', 'builtin')
        randn('state', 1); rand('state', 1);
    else
        rng(1);
    end

    % "Истинные" параметры стенда. Алгоритм идентификации их не видит.
    p.R  = 2.15;     % сопротивление якоря, Ом
    p.L  = 2.4e-3;   % индуктивность, Гн
    p.K  = 0.052;    % Kt = Ke, Н*м/А (В*с/рад)
    p.J  = 2.3e-4;   % момент инерции, кг*м^2
    p.b  = 1.2e-4;   % вязкое трение, Н*м*с/рад
    p.Tc = 4.0e-3;   % сухое трение, Н*м
    p.Vd = 0.3;      % падение напряжения на драйвере, В

    Ts = 1e-3;       % период записи, с

    % Два разных эксперимента: идентификация и проверка
    [t1, u1] = steps_signal(Ts, 20, [0.3 1.0]);
    [t2, u2] = steps_signal(Ts, 10, [0.15 0.7]);

    run_experiment(p, t1, u1, Ts, fullfile(out, 'ident'));
    run_experiment(p, t2, u2, Ts, fullfile(out, 'valid'));
end

function [t, u] = steps_signal(Ts, T, hold_range)
% Ступени случайной амплитуды (-10..10 В) и длительности
    t = (0:Ts:T-Ts)';
    u = zeros(size(t));
    k = round(0.5/Ts) + 1;          % первые 0.5 с двигатель стоит
    while k <= numel(t)
        n = round((hold_range(1) + rand*diff(hold_range)) / Ts);
        u(k:min(k+n-1, numel(t))) = 20*rand - 10;
        k = k + n;
    end
end

function run_experiment(p, t, u, Ts, name)
    N = numel(t);
    sub = 10;   h = Ts/sub;          % мелкий шаг интегрирования
    x = [0; 0; 0];                  % ток, скорость, угол
    X = zeros(N, 3);
    for k = 1:N
        X(k,:) = x.';
        for s = 1:sub               % метод Рунге-Кутты 4-го порядка
            k1 = motor_ode(x,          u(k), p);
            k2 = motor_ode(x + h/2*k1, u(k), p);
            k3 = motor_ode(x + h/2*k2, u(k), p);
            k4 = motor_ode(x + h*k3,   u(k), p);
            x = x + h/6*(k1 + 2*k2 + 2*k3 + k4);
        end
    end

    % Датчики
    lsb = 20/4096;                  % 12-бит АЦП, диапазон +-10 А
    i_meas = X(:,1) + 0.02*randn(N,1);
    i_meas = lsb*round(min(max(i_meas, -10), 10)/lsb);
    cpr = 4000;                     % энкодер 1000 имп/об, x4
    enc = floor(X(:,3)*cpr/(2*pi));

    fid = fopen([name '.csv'], 'w');
    fprintf(fid, 't_s,u_V,i_A,enc_counts\n');
    fprintf(fid, '%.3f,%.4f,%.5f,%d\n', [t u i_meas enc].');
    fclose(fid);

    % График (скорость получена разностью отсчётов энкодера)
    w = [0; diff(enc)]*2*pi/cpr/Ts;
    f = figure('visible', 'off');
    subplot(3,1,1); plot(t, u);      ylabel('u, V');      grid on
    subplot(3,1,2); plot(t, i_meas); ylabel('i, A');      grid on
    subplot(3,1,3); plot(t, w);      ylabel('w, rad/s');  grid on
    xlabel('t, s');
    print(f, [name '.png'], '-dpng', '-r120');
    close(f);
end

function dx = motor_ode(x, u, p)
    i = x(1);  w = x(2);
    v  = u - p.Vd*tanh(i/0.05);     % сглаженное падение на драйвере
    Tf = p.Tc*tanh(w/0.5);          % сглаженное сухое трение
    dx = [(v - p.R*i - p.K*w)/p.L;
          (p.K*i - p.b*w - Tf)/p.J;
          w];
end
