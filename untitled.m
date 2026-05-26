% ========================================================
% 7.5 离散信号下采样（无工具箱版本）
% ========================================================
clear; clc; close all;

%% 1. 初始化系统参数
fs1 = 40000;          % 原采样率 40 kHz
fs2 = 20000;          % 目标采样率 20 kHz
M = fs1 / fs2;        % 降采样因子 (M = 2)
fc = 9900;            % 截止频率 9.9 kHz

%% 2. 生成模拟测试信号 x1[n]
% 生成一个包含 5 kHz (应保留) 和 15 kHz (应滤除) 的信号
T_duration = 0.05;                      % 信号时长 50ms
t = 0 : 1/fs1 : T_duration - 1/fs1;     
f_low = 5000;                           % 5 kHz
f_high = 15000;                         % 15 kHz
x1 = sin(2*pi*f_low*t) + 0.5*sin(2*pi*f_high*t); 

%% 3. 第一步：抗混叠滤波 (使用 FFT 频域滤波替代 fir1)
N = length(x1);
X1_fft = fft(x1);                       % 变换到频域
freqs = (0:N-1) * fs1 / N;              % 计算频率轴

% 设计理想低通滤波器：频率大于 fc 的部分置 0
% 注意：FFT 是对称的，需要处理正负频率
lp_mask = (freqs <= fc) | (freqs >= (fs1 - fc)); 
X1_filtered_fft = X1_fft .* lp_mask;

% 变回时域得到 v[n]
v = real(ifft(X1_filtered_fft));

%% 4. 第二步：执行下采样 (使用索引操作替代 downsample)
% 标准下采样公式：x2[n] = v[M*n]
% 在 MATLAB 中即取第 1, 3, 5... 个点
x2 = v(1:M:end); 

%% 5. 绘制结果对比图
% 计算频谱用于显示
NFFT = 2048;
% 原始信号频谱
X1_mag = abs(fft(x1, NFFT)) / NFFT;
f_axis1 = (0:NFFT/2-1) * (fs1/NFFT);

% 下采样后信号频谱
X2_mag = abs(fft(x2, NFFT)) / (NFFT/M);
f_axis2 = (0:NFFT/2-1) * (fs2/NFFT);

figure('Name', 'Downsampling without Toolbox', 'Color', 'w');

% 子图 1：原始信号
subplot(2,1,1);
plot(f_axis1/1000, X1_mag(1:NFFT/2), 'LineWidth', 1.5);
hold on;
line([9.9 9.9], [0 max(X1_mag)], 'Color', 'r', 'LineStyle', '--');
title(['Original Signal (fs = ', num2str(fs1/1000), ' kHz)']);
xlabel('Frequency (kHz)'); ylabel('Magnitude');
legend('Signal', '9.9 kHz Limit');
grid on;

% 子图 2：处理后信号
subplot(2,1,2);
plot(f_axis2/1000, X2_mag(1:NFFT/2), 'LineWidth', 1.5, 'Color', [0.85 0.33 0.1]);
title(['Downsampled Signal (fs = ', num2str(fs2/1000), ' kHz)']);
xlabel('Frequency (kHz)'); ylabel('Magnitude');
grid on;