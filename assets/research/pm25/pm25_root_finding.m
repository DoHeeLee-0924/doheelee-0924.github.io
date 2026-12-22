clf; clc; close all;
%% 데이터 로드
filename = fullfile(fileparts(mfilename('fullpath')), 'seoul_pm25_hourly.xlsx');
data = readtable(filename, 'VariableNamingRule', 'preserve');
data.Properties.VariableNames = {'Time', 'PM25', 'AirQualityStandard'};

% PM2.5와 임계값 추출
times = data.Time; % 시간 정보
pm25 = data.PM25; % PM2.5 농도
threshold = data.AirQualityStandard(1); % Air Quality Standard

%% Root-Finding 함수 정의
f = @(x) interp1(1:length(pm25), pm25, x) - threshold; % PM2.5와 임계값의 차이

%% Root-Finding 실행 및 시간 측정
max_iter = 100; % 최대 반복 횟수
tol = 1e-6; % 수렴 허용 오차
exceed_regions = diff([0; pm25 > threshold; 0]); % 초과 구간 식별
start_indices = find(exceed_regions == 1); % 초과 구간 시작
end_indices = find(exceed_regions == -1) - 1; % 초과 구간 끝

bisection_roots = [];
newton_roots = [];
secant_roots = [];

% Bisection Method
bisection_start = tic;
for region = 1:length(start_indices)
    t_a = start_indices(region);
    t_b = end_indices(region);
    for i = 1:max_iter
        t_mid = (t_a + t_b) / 2;
        t_mid;
        if abs(f(t_mid)) < tol
            bisection_roots = [bisection_roots, round(t_mid)];
            break;
        end
        if f(t_mid) * f(t_a) < 0
            t_b = t_mid;
        elseif f(t_mid) * f(t_b) < 0
            t_a = t_mid;
        else
            bisection_roots = [bisection_roots, round(t_mid)];
            break;
        end
    end
end
bisection_time = toc(bisection_start);

% Newton-Raphson Method
newton_start = tic;
for region = 1:length(start_indices)
    t = start_indices(region);
    f_prime = @(x) (f(x + 1e-6) - f(x)) / 1e-6;
    for i = 1:max_iter
        t_next = t - f(t) / f_prime(t);
        if abs(f(t_next)) < tol
            newton_roots = [newton_roots, round(t_next)];
            break;
        end
        t = t_next;
    end
end
newton_time = toc(newton_start);

% Secant Method
secant_start = tic;
for region = 1:length(start_indices)
    t0 = start_indices(region);
    t1 = t0 + 1;
    for i = 1:max_iter
        f_t0 = f(t0);
        f_t1 = f(t1);
        t_next = t1 - f_t1 * (t1 - t0) / (f_t1 - f_t0);
        if abs(f(t_next)) < tol
            secant_roots = [secant_roots, round(t_next)];
            break;
        end
        t0 = t1;
        t1 = t_next;
    end
end
secant_time = toc(secant_start);

%% 정확도 계산
actual_exceed_indices = find(pm25 > threshold); % 실제 초과 지점
methods_roots = {bisection_roots, newton_roots, secant_roots};

accuracy = zeros(1, 3); % 정확도 저장
for i = 1:3
    found_roots = unique(methods_roots{i}); % 중복 제거
    accuracy(i) = sum(ismember(actual_exceed_indices, found_roots)) / length(actual_exceed_indices) * 100;
end

%% 첫 번째 figure
figure;

% 1. 원본 그래프
subplot(2, 2, 1);
plot(1:length(pm25), pm25, '-', 'DisplayName', 'PM2.5 Concentration');
hold on;
yline(threshold, '--r', 'Threshold (35 µg/m³)', 'DisplayName', 'Threshold');
scatter(actual_exceed_indices, pm25(actual_exceed_indices), 10, 'filled', 'DisplayName', 'Actual Exceed');
xticks(1:round(length(times)/10):length(times));
xticklabels(times(1:round(length(times)/10):end));
xtickangle(45);
xlabel('Time');
ylabel('PM2.5 Concentration (µg/m³)');
title('PM2.5 Concentration with Actual Exceed Points');
legend;
grid on;

% 2. Bisection Results
subplot(2, 2, 2);
plot(1:length(pm25), pm25, '-', 'DisplayName', 'PM2.5 Concentration');
hold on;
yline(threshold, '--r', 'Threshold');
scatter(bisection_roots, pm25(bisection_roots), 10, 'filled', 'DisplayName', 'Bisection Results');
xticks(1:round(length(times)/10):length(times));
xticklabels(times(1:round(length(times)/10):end));
xtickangle(45);
xlabel('Time');
ylabel('PM2.5 Concentration (µg/m³)');
title('Bisection Method Results');
legend;
grid on;

% 3. Newton Results
subplot(2, 2, 3);
plot(1:length(pm25), pm25, '-', 'DisplayName', 'PM2.5 Concentration');
hold on;
yline(threshold, '--r', 'Threshold');
scatter(newton_roots, pm25(newton_roots), 10, 'filled', 'DisplayName', 'Newton Results');
xticks(1:round(length(times)/10):length(times));
xticklabels(times(1:round(length(times)/10):end));
xtickangle(45);
xlabel('Time');
ylabel('PM2.5 Concentration (µg/m³)');
title('Newton-Raphson Method Results');
legend;
grid on;

% 4. Secant Results
subplot(2, 2, 4);
plot(1:length(pm25), pm25, '-', 'DisplayName', 'PM2.5 Concentration');
hold on;
yline(threshold, '--r', 'Threshold');
scatter(secant_roots, pm25(secant_roots), 10, 'filled', 'DisplayName', 'Secant Results');
xticks(1:round(length(times)/10):length(times));
xticklabels(times(1:round(length(times)/10):end));
xtickangle(45);
xlabel('Time');
ylabel('PM2.5 Concentration (µg/m³)');
title('Secant Method Results');
legend;
grid on;

%% 두 번째 figure
figure;

% 1. 실행 시간
subplot(2, 1, 1);
bar([bisection_time, newton_time, secant_time], 'FaceColor', [0.7 0.7 0.9]);
ylabel('Execution Time (s)');
xticks(1:3);
xticklabels({'Bisection', 'Newton-Raphson', 'Secant'});
title('Execution Time of Root-Finding Methods');
grid on;

% 2. 정확도 비교
subplot(2, 1, 2);
bar(accuracy, 'FaceColor', [0.5 0.7 0.5]);
ylabel('Accuracy (%)');
xticks(1:3);
xticklabels({'Bisection', 'Newton-Raphson', 'Secant'});
title('Accuracy of Root-Finding Methods');
grid on;

sgtitle('Root-Finding Methods: Time and Accuracy Comparison');

%% 결과 출력
fprintf('Actual Exceed Points (Times):\n');
disp(times(actual_exceed_indices));

fprintf('\nBisection Method 초과 지점 (Times):\n');
if isempty(bisection_roots)
    fprintf('No exceed points found using Bisection Method.\n');
else
    disp(times(unique(bisection_roots)));
end

fprintf('\nNewton-Raphson Method 초과 지점 (Times):\n');
if isempty(newton_roots)
    fprintf('No exceed points found using Newton-Raphson Method.\n');
else
    disp(times(unique(newton_roots)));
end

fprintf('\nSecant Method 초과 지점 (Times):\n');
if isempty(secant_roots)
    fprintf('No exceed points found using Secant Method.\n');
else
    disp(times(unique(secant_roots)));
end

%% 정확도 및 시간 비교
fprintf('\nAccuracy of Methods (%%):\n');
fprintf('Bisection Method: %.2f%%\n', accuracy(1));
fprintf('Newton-Raphson Method: %.2f%%\n', accuracy(2));
fprintf('Secant Method: %.2f%%\n', accuracy(3));

fprintf('\nExecution Time (seconds):\n');
fprintf('Bisection Method: %.6f s\n', bisection_time);
fprintf('Newton-Raphson Method: %.6f s\n', newton_time);
fprintf('Secant Method: %.6f s\n', secant_time);