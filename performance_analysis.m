%% DSSS、FHSS和OFDM性能分析
% 分析不同信噪比下的误码率性能

clear all; close all; clc;

%% 参数设置
fs = 10000;           % 采样频率 (Hz)
Tb = 0.001;           % 比特周期 (s)
N = 1000;             % 仿真比特数（增加以提高统计可靠性）

% DSSS参数
chip_rate = 10;       % 码片速率 (码片/比特)
spreading_code = [1 0 1 1 0 1 0 0 1 1]; % 扩频码

% FHSS参数
num_hop_frequencies = 8;  % 跳频频率数量
hop_duration = 0.01;      % 跳频持续时间 (s)

% OFDM参数
num_subcarriers = 64;     % 子载波数量
cp_length = 16;           % 循环前缀长度

% 信噪比范围
SNR_dB_range = 0:2:20;
num_snr = length(SNR_dB_range);

% 存储结果
dsss_ber_array = zeros(1, num_snr);
fhss_ber_array = zeros(1, num_snr);
ofdm_ber_array = zeros(1, num_snr);

fprintf('开始性能分析...\n');
fprintf('信噪比范围: %d dB 到 %d dB\n', min(SNR_dB_range), max(SNR_dB_range));

%% 生成测试数据
data_bits = randi([0 1], 1, N);

%% 性能分析循环
for i = 1:num_snr
    SNR_dB = SNR_dB_range(i);
    fprintf('处理 SNR = %d dB (%d/%d)...\n', SNR_dB, i, num_snr);
    
    % DSSS仿真
    [~, dsss_demodulated, dsss_ber] = dsss_simulation(data_bits, fs, Tb, SNR_dB, spreading_code, chip_rate);
    dsss_ber_array(i) = dsss_ber;
    
    % FHSS仿真
    [~, fhss_demodulated, fhss_ber] = fhss_simulation(data_bits, fs, Tb, SNR_dB, num_hop_frequencies, hop_duration);
    fhss_ber_array(i) = fhss_ber;
    
    % OFDM仿真
    [~, ofdm_demodulated, ofdm_ber] = ofdm_simulation(data_bits, fs, Tb, SNR_dB, num_subcarriers, cp_length);
    ofdm_ber_array(i) = ofdm_ber;
end

%% 绘制性能曲线
figure('Position', [100, 100, 800, 600]);

% 误码率性能曲线
semilogy(SNR_dB_range, dsss_ber_array, 'ro-', 'LineWidth', 2, 'MarkerSize', 8);
hold on;
semilogy(SNR_dB_range, fhss_ber_array, 'bs-', 'LineWidth', 2, 'MarkerSize', 8);
semilogy(SNR_dB_range, ofdm_ber_array, 'gd-', 'LineWidth', 2, 'MarkerSize', 8);

% 理论BPSK误码率曲线（作为参考）
SNR_linear = 10.^(SNR_dB_range/10);
theoretical_ber = qfunc(sqrt(2*SNR_linear));
semilogy(SNR_dB_range, theoretical_ber, 'k--', 'LineWidth', 2);

grid on;
xlabel('信噪比 (dB)', 'FontSize', 12);
ylabel('误码率 (BER)', 'FontSize', 12);
title('DSSS vs FHSS vs OFDM 误码率性能比较', 'FontSize', 14, 'FontWeight', 'bold');
legend('DSSS仿真', 'FHSS仿真', 'OFDM仿真', '理论BPSK', 'Location', 'southwest');
ylim([1e-4, 1]);

% 添加性能增益分析
fprintf('\n=== 性能分析结果 ===\n');
for i = 1:num_snr
    if dsss_ber_array(i) > 0 && fhss_ber_array(i) > 0
        gain_dsss_fhss = 10*log10(dsss_ber_array(i) / fhss_ber_array(i));
        fprintf('SNR = %d dB: DSSS相对于FHSS的增益 = %.2f dB\n', SNR_dB_range(i), gain_dsss_fhss);
    end
    if ofdm_ber_array(i) > 0 && fhss_ber_array(i) > 0
        gain_ofdm_fhss = 10*log10(ofdm_ber_array(i) / fhss_ber_array(i));
        fprintf('SNR = %d dB: OFDM相对于FHSS的增益 = %.2f dB\n', SNR_dB_range(i), gain_ofdm_fhss);
    end
    if ofdm_ber_array(i) > 0 && dsss_ber_array(i) > 0
        gain_ofdm_dsss = 10*log10(ofdm_ber_array(i) / dsss_ber_array(i));
        fprintf('SNR = %d dB: OFDM相对于DSSS的增益 = %.2f dB\n', SNR_dB_range(i), gain_ofdm_dsss);
    end
end

% 保存性能曲线
saveas(gcf, 'performance_comparison.png');
fprintf('性能分析图已保存为: performance_comparison.png\n');

%% 创建性能总结表格
fprintf('\n=== 性能总结 ===\n');
fprintf('信噪比(dB)\tDSSS误码率\tFHSS误码率\tOFDM误码率\n');
fprintf('--------\t--------\t--------\t--------\n');
for i = 1:num_snr
    fprintf('%d\t\t%.6f\t%.6f\t%.6f\n', SNR_dB_range(i), dsss_ber_array(i), fhss_ber_array(i), ofdm_ber_array(i));
end

%% 保存数据
save('performance_data.mat', 'SNR_dB_range', 'dsss_ber_array', 'fhss_ber_array', 'ofdm_ber_array', 'theoretical_ber');
fprintf('性能数据已保存为: performance_data.mat\n'); 