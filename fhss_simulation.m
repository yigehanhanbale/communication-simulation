function [modulated_signal, demodulated_bits, ber] = fhss_simulation(data_bits, fs, Tb, SNR_dB, num_hop_frequencies, hop_duration)
% FHSS仿真函数
% 输入参数:
%   data_bits: 原始比特数据
%   fs: 采样频率
%   Tb: 比特周期
%   SNR_dB: 信噪比(dB)
%   num_hop_frequencies: 跳频频率数量
%   hop_duration: 跳频持续时间
% 输出参数:
%   modulated_signal: 调制后的信号
%   demodulated_bits: 解调后的比特
%   ber: 误码率

fprintf('FHSS调制开始...\n');

%% 参数计算
N = length(data_bits);
samples_per_bit = round(fs * Tb);
samples_per_hop = round(fs * hop_duration);
total_samples = N * samples_per_bit;

% 时间轴
t = (0:total_samples-1) / fs;

%% 1. 生成跳频序列
fprintf('步骤1: 生成跳频序列...\n');
base_freq = 1000; % 基础频率
freq_spacing = 500; % 频率间隔
hop_frequencies = base_freq + (0:num_hop_frequencies-1) * freq_spacing;

% 随机跳频序列
num_hops = ceil(total_samples / samples_per_hop);
hop_sequence = randi([1, num_hop_frequencies], 1, num_hops);

%% 2. 生成跳频载波
fprintf('步骤2: 生成跳频载波...\n');
carrier_signal = zeros(1, total_samples);
for i = 1:num_hops
    start_sample = (i-1) * samples_per_hop + 1;
    end_sample = min(i * samples_per_hop, total_samples);
    
    freq_idx = hop_sequence(i);
    freq = hop_frequencies(freq_idx);
    
    hop_time = (start_sample-1:end_sample-1) / fs;
    carrier_signal(start_sample:end_sample) = cos(2*pi*freq*hop_time);
end

%% 3. 生成调制信号
fprintf('步骤3: 生成调制信号...\n');
modulated_signal = zeros(1, total_samples);
for i = 1:N
    start_idx = (i-1) * samples_per_bit + 1;
    end_idx = i * samples_per_bit;
    
    if data_bits(i) == 1
        modulated_signal(start_idx:end_idx) = carrier_signal(start_idx:end_idx);
    else
        modulated_signal(start_idx:end_idx) = -carrier_signal(start_idx:end_idx);
    end
end

%% 4. 添加噪声
fprintf('步骤4: 添加AWGN噪声...\n');
signal_power = mean(modulated_signal.^2);
noise_power = signal_power / (10^(SNR_dB/10));
noise = sqrt(noise_power) * randn(size(modulated_signal));
noisy_signal = modulated_signal + noise;

%% 5. 解调过程
fprintf('步骤5: 开始解调...\n');

% 使用相同的跳频序列进行解调
demod_signal = zeros(1, total_samples);
for i = 1:num_hops
    start_sample = (i-1) * samples_per_hop + 1;
    end_sample = min(i * samples_per_hop, total_samples);
    
    freq_idx = hop_sequence(i);
    freq = hop_frequencies(freq_idx);
    
    hop_time = (start_sample-1:end_sample-1) / fs;
    local_carrier = cos(2*pi*freq*hop_time);
    
    demod_signal(start_sample:end_sample) = noisy_signal(start_sample:end_sample) .* local_carrier;
end

%% 6. 低通滤波
fprintf('步骤6: 低通滤波...\n');
cutoff_freq = min(hop_frequencies) / 2;
[b, a] = butter(4, cutoff_freq/(fs/2), 'low');
filtered_signal = filtfilt(b, a, demod_signal);

%% 7. 比特判决
fprintf('步骤7: 比特判决...\n');
demodulated_bits = zeros(1, N);
for i = 1:N
    start_idx = (i-1) * samples_per_bit + 1;
    end_idx = i * samples_per_bit;
    
    bit_energy = sum(filtered_signal(start_idx:end_idx));
    demodulated_bits(i) = (bit_energy > 0);
end

%% 8. 计算误码率
ber = sum(demodulated_bits ~= data_bits) / N;
fprintf('FHSS解调完成，误码率: %.4f\n', ber);

end 