function plot_results(data_bits, dsss_modulated, dsss_demodulated, fhss_modulated, fhss_demodulated, ofdm_modulated, ofdm_demodulated, fs, Tb)
% 绘制仿真结果
% 输入参数:
%   data_bits: 原始比特数据
%   dsss_modulated: DSSS调制信号
%   dsss_demodulated: DSSS解调比特
%   fhss_modulated: FHSS调制信号
%   fhss_demodulated: FHSS解调比特
%   ofdm_modulated: OFDM调制信号
%   ofdm_demodulated: OFDM解调比特
%   fs: 采样频率
%   Tb: 比特周期

N = length(data_bits);
samples_per_bit = round(fs * Tb);
total_samples = N * samples_per_bit;
t = (0:total_samples-1) / fs;

%% 创建图形窗口
figure('Position', [100, 100, 1400, 1000]);

%% 1. 原始数据
subplot(5,3,1);
stem(1:N, data_bits, 'b-', 'LineWidth', 2);
title('原始比特数据', 'FontSize', 12);
xlabel('比特序号');
ylabel('比特值');
ylim([-0.2, 1.2]);
grid on;

%% 2. DSSS调制信号
subplot(5,3,2);
plot(t(1:min(1000, length(t))), dsss_modulated(1:min(1000, length(dsss_modulated))), 'r-', 'LineWidth', 1);
title('DSSS调制信号 (前1000个采样点)', 'FontSize', 12);
xlabel('时间 (s)');
ylabel('幅度');
grid on;

%% 3. DSSS解调结果
subplot(5,3,3);
stem(1:N, dsss_demodulated, 'g-', 'LineWidth', 2);
title('DSSS解调比特', 'FontSize', 12);
xlabel('比特序号');
ylabel('比特值');
ylim([-0.2, 1.2]);
grid on;

%% 4. FHSS调制信号
subplot(5,3,4);
plot(t(1:min(1000, length(t))), fhss_modulated(1:min(1000, length(fhss_modulated))), 'm-', 'LineWidth', 1);
title('FHSS调制信号 (前1000个采样点)', 'FontSize', 12);
xlabel('时间 (s)');
ylabel('幅度');
grid on;

%% 5. FHSS解调结果
subplot(5,3,5);
stem(1:N, fhss_demodulated, 'c-', 'LineWidth', 2);
title('FHSS解调比特', 'FontSize', 12);
xlabel('比特序号');
ylabel('比特值');
ylim([-0.2, 1.2]);
grid on;

%% 6. OFDM调制信号
subplot(5,3,6);
plot(t(1:min(1000, length(t))), abs(ofdm_modulated(1:min(1000, length(ofdm_modulated)))), 'k-', 'LineWidth', 1);
title('OFDM调制信号幅度 (前1000个采样点)', 'FontSize', 12);
xlabel('时间 (s)');
ylabel('幅度');
grid on;

%% 7. OFDM解调结果
subplot(5,3,7);
stem(1:N, ofdm_demodulated, 'y-', 'LineWidth', 2);
title('OFDM解调比特', 'FontSize', 12);
xlabel('比特序号');
ylabel('比特值');
ylim([-0.2, 1.2]);
grid on;

%% 8. DSSS信号频谱
subplot(5,3,8);
N_fft = 2^nextpow2(length(dsss_modulated));
freq = (0:N_fft-1) * fs / N_fft;
dsss_spectrum = abs(fft(dsss_modulated, N_fft));
plot(freq(1:N_fft/2), dsss_spectrum(1:N_fft/2), 'r-', 'LineWidth', 1);
title('DSSS信号频谱', 'FontSize', 12);
xlabel('频率 (Hz)');
ylabel('幅度');
grid on;

%% 9. FHSS信号频谱
subplot(5,3,9);
fhss_spectrum = abs(fft(fhss_modulated, N_fft));
plot(freq(1:N_fft/2), fhss_spectrum(1:N_fft/2), 'm-', 'LineWidth', 1);
title('FHSS信号频谱', 'FontSize', 12);
xlabel('频率 (Hz)');
ylabel('幅度');
grid on;

%% 10. OFDM信号频谱
subplot(5,3,10);
ofdm_spectrum = abs(fft(ofdm_modulated, N_fft));
plot(freq(1:N_fft/2), ofdm_spectrum(1:N_fft/2), 'k-', 'LineWidth', 1);
title('OFDM信号频谱', 'FontSize', 12);
xlabel('频率 (Hz)');
ylabel('幅度');
grid on;

%% 11. 误码率比较
subplot(5,3,11);
dsss_errors = sum(dsss_demodulated ~= data_bits);
fhss_errors = sum(fhss_demodulated ~= data_bits);
ofdm_errors = sum(ofdm_demodulated ~= data_bits);
dsss_ber = dsss_errors / N;
fhss_ber = fhss_errors / N;
ofdm_ber = ofdm_errors / N;

bar([dsss_ber, fhss_ber, ofdm_ber], 'FaceColor', [0.3, 0.6, 0.9]);
set(gca, 'XTickLabel', {'DSSS', 'FHSS', 'OFDM'});
title('误码率比较', 'FontSize', 12);
ylabel('误码率');

% 修复ylim问题：当误码率为0时设置最小值为0.001
max_ber = max([dsss_ber, fhss_ber, ofdm_ber]);
if max_ber == 0
    ylim([0, 0.001]);
else
    ylim([0, max_ber * 1.2]);
end
grid on;

% 在柱状图上添加数值标签
text(1, dsss_ber, sprintf('%.4f', dsss_ber), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
text(2, fhss_ber, sprintf('%.4f', fhss_ber), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');
text(3, ofdm_ber, sprintf('%.4f', ofdm_ber), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom');

%% 添加总标题
sgtitle('DSSS、FHSS和OFDM信号调制解调仿真结果', 'FontSize', 16, 'FontWeight', 'bold');

%% 保存图形
saveas(gcf, 'dsss_fhss_ofdm_simulation_results.png');
fprintf('仿真结果图已保存为: dsss_fhss_ofdm_simulation_results.png\n');

end 