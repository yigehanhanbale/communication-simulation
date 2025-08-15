%% DSSS、FHSS和OFDM信号调制解调仿真
% 作者：一个憨憨罢了
% 日期：2025.08.15
% 功能：演示直接序列扩频(DSSS)、跳频扩频(FHSS)和正交频分复用(OFDM)的调制解调过程

clear all; close all; clc;

%% 参数设置
fs = 100000;           % 采样频率 (Hz)
Tb = 0.01;           % 比特周期 (s)
N = 100;              % 仿真比特数
SNR_dB = 10;          % 信噪比 (dB)

% DSSS参数
chip_rate = 10;       % 码片速率 (码片/比特)
spreading_code = [1 0 1 1 0 1 0 0 1 1]; % 扩频码

% FHSS参数
num_hop_frequencies = 8;  % 跳频频率数量
hop_duration = 0.0001;      % 跳频持续时间 (s)

% OFDM参数
num_subcarriers = 64;     % 子载波数量
cp_length = 16;           % 循环前缀长度

fprintf('开始DSSS、FHSS和OFDM仿真...\n');

%% 生成原始数据
data_bits = randi([0 1], 1, N);
fprintf('生成了 %d 个随机比特数据\n', N);

%% DSSS仿真
fprintf('\n=== DSSS仿真 ===\n');
[dsss_modulated, dsss_demodulated, dsss_ber] = dsss_simulation(data_bits, fs, Tb, SNR_dB, spreading_code, chip_rate);

%% FHSS仿真
fprintf('\n=== FHSS仿真 ===\n');
[fhss_modulated, fhss_demodulated, fhss_ber] = fhss_simulation(data_bits, fs, Tb, SNR_dB, num_hop_frequencies, hop_duration);

%% OFDM仿真
fprintf('\n=== OFDM仿真 ===\n');
[ofdm_modulated, ofdm_demodulated, ofdm_ber] = ofdm_simulation(data_bits, fs, Tb, SNR_dB, num_subcarriers, cp_length);

%% 结果比较和显示
fprintf('\n=== 仿真结果比较 ===\n');
fprintf('DSSS误码率: %.4f\n', dsss_ber);
fprintf('FHSS误码率: %.4f\n', fhss_ber);
fprintf('OFDM误码率: %.4f\n', ofdm_ber);

% 绘制结果
plot_results(data_bits, dsss_modulated, dsss_demodulated, fhss_modulated, fhss_demodulated, ofdm_modulated, ofdm_demodulated, fs, Tb);

fprintf('\n仿真完成！\n'); 