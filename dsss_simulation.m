function [modulated_signal, demodulated_bits, ber] = dsss_simulation(data_bits, fs, Tb, SNR_dB, spreading_code, chip_rate)
% DSSS仿真函数
% 输入参数:
%   data_bits: 原始比特数据
%   fs: 采样频率
%   Tb: 比特周期
%   SNR_dB: 信噪比(dB)
%   spreading_code: 扩频码
%   chip_rate: 码片速率
% 输出参数:
%   modulated_signal: 调制后的信号
%   demodulated_bits: 解调后的比特
%   ber: 误码率

fprintf('DSSS调制开始...\n');

%% 参数计算
N = length(data_bits);
samples_per_bit = round(fs * Tb);
samples_per_chip = samples_per_bit / chip_rate;
total_samples = N * samples_per_bit;

% 时间轴
t = (0:total_samples-1) / fs;

%% 1. 数据扩频
fprintf('步骤1: 数据扩频...\n');
spread_data = [];
for i = 1:N
    if data_bits(i) == 1
        spread_data = [spread_data, spreading_code];
    else
        spread_data = [spread_data, -spreading_code];
    end
end

%% 2. 生成扩频信号
fprintf('步骤2: 生成扩频信号...\n');
spread_signal = [];
for i = 1:length(spread_data)
    chip_samples = spread_data(i) * ones(1, samples_per_chip);
    spread_signal = [spread_signal, chip_samples];
end

%% 3. BPSK调制
fprintf('步骤3: BPSK调制...\n');
fc = 1000; % 载波频率
carrier = cos(2*pi*fc*t);
modulated_signal = spread_signal .* carrier;

%% 4. 添加噪声
fprintf('步骤4: 添加AWGN噪声...\n');
signal_power = mean(modulated_signal.^2);
noise_power = signal_power / (10^(SNR_dB/10));
noise = sqrt(noise_power) * randn(size(modulated_signal));
noisy_signal = modulated_signal + noise;

%% 5. 解调过程
fprintf('步骤5: 开始解调...\n');

% 相干解调
demod_carrier = cos(2*pi*fc*t);
demod_signal = noisy_signal .* demod_carrier;

% 低通滤波
cutoff_freq = fc/2;
[b, a] = butter(4, cutoff_freq/(fs/2), 'low');
filtered_signal = filtfilt(b, a, demod_signal);

%% 6. 解扩频
fprintf('步骤6: 解扩频...\n');
despread_signal = [];
for i = 1:N
    start_idx = (i-1) * samples_per_bit + 1;
    end_idx = i * samples_per_bit;
    bit_signal = filtered_signal(start_idx:end_idx);
    
    % 与扩频码相关
    correlation = 0;
    for j = 1:chip_rate
        chip_start = (j-1) * samples_per_chip + 1;
        chip_end = j * samples_per_chip;
        chip_signal = bit_signal(chip_start:chip_end);
        correlation = correlation + spreading_code(j) * mean(chip_signal);
    end
    
    despread_signal = [despread_signal, correlation];
end

%% 7. 判决
fprintf('步骤7: 比特判决...\n');
demodulated_bits = (despread_signal > 0);

%% 8. 计算误码率
ber = sum(demodulated_bits ~= data_bits) / N;
fprintf('DSSS解调完成，误码率: %.4f\n', ber);

end 