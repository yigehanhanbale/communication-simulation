function [modulated_signal, demodulated_bits, ber] = ofdm_simulation(data_bits, fs, Tb, SNR_dB, num_subcarriers, cp_length)
% OFDM仿真函数
% 输入参数:
%   data_bits: 原始比特数据
%   fs: 采样频率
%   Tb: 比特周期
%   SNR_dB: 信噪比(dB)
%   num_subcarriers: 子载波数量
%   cp_length: 循环前缀长度
% 输出参数:
%   modulated_signal: 调制后的信号
%   demodulated_bits: 解调后的比特
%   ber: 误码率

fprintf('OFDM调制开始...\n');

%% 参数计算
N = length(data_bits);
samples_per_bit = round(fs * Tb);
total_samples = N * samples_per_bit;

% 时间轴
t = (0:total_samples-1) / fs;

%% 1. 数据分组和QPSK调制
fprintf('步骤1: 数据分组和QPSK调制...\n');
% 将比特数据分组为OFDM符号
bits_per_symbol = 2 * num_subcarriers; % QPSK调制，每个子载波2比特
num_symbols = ceil(N / bits_per_symbol);

% 填充数据到完整的OFDM符号
padded_bits = [data_bits, zeros(1, num_symbols * bits_per_symbol - N)];

% QPSK调制映射
qpsk_symbols = zeros(num_symbols, num_subcarriers);
for i = 1:num_symbols
    start_bit = (i-1) * bits_per_symbol + 1;
    end_bit = i * bits_per_symbol;
    symbol_bits = padded_bits(start_bit:end_bit);
    
    for j = 1:num_subcarriers
        bit_idx = (j-1) * 2 + 1;
        if bit_idx <= length(symbol_bits)
            % QPSK映射: 00->1+j, 01->-1+j, 10->1-j, 11->-1-j
            if symbol_bits(bit_idx) == 0 && symbol_bits(bit_idx+1) == 0
                qpsk_symbols(i, j) = 1 + 1j;
            elseif symbol_bits(bit_idx) == 0 && symbol_bits(bit_idx+1) == 1
                qpsk_symbols(i, j) = -1 + 1j;
            elseif symbol_bits(bit_idx) == 1 && symbol_bits(bit_idx+1) == 0
                qpsk_symbols(i, j) = 1 - 1j;
            else
                qpsk_symbols(i, j) = -1 - 1j;
            end
        end
    end
end

%% 2. IFFT变换
fprintf('步骤2: IFFT变换...\n');
time_symbols = ifft(qpsk_symbols, num_subcarriers, 2);

%% 3. 添加循环前缀
fprintf('步骤3: 添加循环前缀...\n');
cp_symbols = zeros(num_symbols, num_subcarriers + cp_length);
for i = 1:num_symbols
    cp_symbols(i, :) = [time_symbols(i, end-cp_length+1:end), time_symbols(i, :)];
end

%% 4. 串行化
fprintf('步骤4: 串行化...\n');
modulated_signal = reshape(cp_symbols.', 1, []);

% 如果信号长度不匹配，进行截断或补零
if length(modulated_signal) > total_samples
    modulated_signal = modulated_signal(1:total_samples);
elseif length(modulated_signal) < total_samples
    modulated_signal = [modulated_signal, zeros(1, total_samples - length(modulated_signal))];
end

%% 5. 添加噪声
fprintf('步骤5: 添加AWGN噪声...\n');
signal_power = mean(abs(modulated_signal).^2);
noise_power = signal_power / (10^(SNR_dB/10));
noise = sqrt(noise_power/2) * (randn(size(modulated_signal)) + 1j*randn(size(modulated_signal)));
noisy_signal = modulated_signal + noise;

%% 6. 解调过程
fprintf('步骤6: 开始解调...\n');

% 重新分组为OFDM符号
symbol_length = num_subcarriers + cp_length;
num_received_symbols = floor(length(noisy_signal) / symbol_length);
received_symbols = zeros(num_received_symbols, symbol_length);

for i = 1:num_received_symbols
    start_idx = (i-1) * symbol_length + 1;
    end_idx = i * symbol_length;
    received_symbols(i, :) = noisy_signal(start_idx:end_idx);
end

%% 7. 去除循环前缀
fprintf('步骤7: 去除循环前缀...\n');
symbols_without_cp = received_symbols(:, cp_length+1:end);

%% 8. FFT变换
fprintf('步骤8: FFT变换...\n');
freq_symbols = fft(symbols_without_cp, num_subcarriers, 2);

%% 9. QPSK解调
fprintf('步骤9: QPSK解调...\n');
demodulated_bits = [];
for i = 1:min(num_received_symbols, num_symbols)
    for j = 1:num_subcarriers
        symbol = freq_symbols(i, j);
        
        % 计算到各个QPSK星座点的距离
        distances = abs(symbol - [1+1j, -1+1j, 1-1j, -1-1j]);
        [~, min_idx] = min(distances);
        
        % 根据最小距离判决比特
        switch min_idx
            case 1 % 1+1j -> 00
                demodulated_bits = [demodulated_bits, 0, 0];
            case 2 % -1+1j -> 01
                demodulated_bits = [demodulated_bits, 0, 1];
            case 3 % 1-1j -> 10
                demodulated_bits = [demodulated_bits, 1, 0];
            case 4 % -1-1j -> 11
                demodulated_bits = [demodulated_bits, 1, 1];
        end
    end
end

% 截取到原始数据长度
demodulated_bits = demodulated_bits(1:N);

%% 10. 计算误码率
ber = sum(demodulated_bits ~= data_bits) / N;
fprintf('OFDM解调完成，误码率: %.4f\n', ber);

end 