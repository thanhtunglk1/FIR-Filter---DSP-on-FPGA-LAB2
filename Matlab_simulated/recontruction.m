% MATLAB Code for analyzing 24-bit hex audio data
% Sampling frequency: 48kHz, 4096 samples

clear all; close all; clc;

% Basic parameters
fs = 48000;           % Sampling frequency (Hz)
N  = 722400;            % Number of samples
%N  = 2048;            % Number of samples
%N  = 4096;            % Number of samples
T  = 1/fs;            % Sampling period
t  = (0:N-1) * T;     % Time vector

% Read data from file 1
%&filename1 = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/01_tb/signal_in.txt';  % Change to your file name
%filename1 = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/audio_samp_hex.txt';  % Change to your file name
%filename2 = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/01_tb/signal_out.txt';  % Change to your file name
filename1 = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/99_doc/audio_samp_hex.txt';
filename2 = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/99_doc/audio_filter.txt';
% Read data from both files
try
    % Read file 1
    fid1 = fopen(filename1, 'r');
    if fid1 == -1
        error('Cannot open file: %s', filename1);
    end
    hex_data1 = textscan(fid1, '%s');
    fclose(fid1);
    
    % Read file 2
    fid2 = fopen(filename2, 'r');
    if fid2 == -1
        error('Cannot open file: %s', filename2);
    end
    hex_data2 = textscan(fid2, '%s');
    fclose(fid2);
    
    % Process data from file 1
    hex_strings1 = hex_data1{1};
    data1 = zeros(length(hex_strings1), 1);
    data1_raw = zeros(length(hex_strings1), 1);  % Store raw decimal values
    
    for i = 1:length(hex_strings1)
        hex_str = hex_strings1{i};
        
        % Remove '0x' prefix if present
        if length(hex_str) > 2 && strcmp(hex_str(1:2), '0x')
            hex_str = hex_str(3:end);
        elseif length(hex_str) > 2 && strcmp(hex_str(1:2), '0X')
            hex_str = hex_str(3:end);
        end
        
        % Convert hex to 24-bit integer
        decimal_val = hex2dec(hex_str);
        
        % Handle 24-bit signed number (two's complement)
        if decimal_val >= 2^23
            decimal_val = decimal_val - 2^24;
        end
        
        % Store raw value
        data1_raw(i) = decimal_val;
        
        % Normalize to [-1, 1]
        data1(i) = decimal_val / (2^23 - 1);
    end
    
    % Process data from file 2
    hex_strings2 = hex_data2{1};
    data2 = zeros(length(hex_strings2), 1);
    data2_raw = zeros(length(hex_strings2), 1);  % Store raw decimal values
    
    for i = 1:length(hex_strings2)
        hex_str = hex_strings2{i};
        
        % Remove '0x' prefix if present
        if length(hex_str) > 2 && strcmp(hex_str(1:2), '0x')
            hex_str = hex_str(3:end);
        elseif length(hex_str) > 2 && strcmp(hex_str(1:2), '0X')
            hex_str = hex_str(3:end);
        end
        
        % Convert hex to 24-bit integer
        decimal_val = hex2dec(hex_str);
        
        % Handle 24-bit signed number (two's complement)
        if decimal_val >= 2^23
            decimal_val = decimal_val - 2^24;
        end
        
        % Store raw value
        data2_raw(i) = decimal_val;
        
        % Normalize to [-1, 1]
        data2(i) = decimal_val / (2^23 - 1);
    end
    
    % Ensure exactly N samples
    if length(data1) ~= N
        warning('File 1 has %d samples instead of %d samples', length(data1), N);
        data1 = data1(1:min(length(data1), N));
        data1_raw = data1_raw(1:min(length(data1_raw), N));
        if length(data1) < N
            data1 = [data1; zeros(N - length(data1), 1)];
            data1_raw = [data1_raw; zeros(N - length(data1_raw), 1)];
        end
    end
    
    if length(data2) ~= N
        warning('File 2 has %d samples instead of %d samples', length(data2), N);
        data2 = data2(1:min(length(data2), N));
        data2_raw = data2_raw(1:min(length(data2_raw), N));
        if length(data2) < N
            data2 = [data2; zeros(N - length(data2), 1)];
            data2_raw = [data2_raw; zeros(N - length(data2_raw), 1)];
        end
    end
    
catch ME
    fprintf('Error reading file: %s\n', ME.message);
    return;
end

% Update time vector according to actual length
t1 = (0:length(data1)-1) * T;
t2 = (0:length(data2)-1) * T;

% Calculate FFT
fft1 = fft(data1);
fft2 = fft(data2);

% Calculate magnitude spectrum (take only first half due to symmetry)
mag1 = abs(fft1(1:floor(length(fft1)/2)+1));
mag2 = abs(fft2(1:floor(length(fft2)/2)+1));

% Frequency vector
f1 = (0:length(mag1)-1) * fs / length(data1);
f2 = (0:length(mag2)-1) * fs / length(data2);

% Convert to dB
mag1_dB = 20 * log10(mag1 + eps);  % eps to avoid log(0)
mag2_dB = 20 * log10(mag2 + eps);

%% ========== CALCULATE AMPLITUDE ANALYSIS ==========
% Define valid range (24-bit signed)
min_valid = hex2dec('800000') - 2^24;  % -8388608
max_valid = hex2dec('7FFFFF');         % 8388607

% Find max and min in raw data
max1_raw = max(data1_raw);
min1_raw = min(data1_raw);
max2_raw = max(data2_raw);
min2_raw = min(data2_raw);

% Calculate peak-to-peak amplitude
pp1_raw = max1_raw - min1_raw;
pp2_raw = max2_raw - min2_raw;

% Calculate percentage of dynamic range used
dynamic_range_total = max_valid - min_valid;  % 16777215
usage1_percent = (pp1_raw / dynamic_range_total) * 100;
usage2_percent = (pp2_raw / dynamic_range_total) * 100;

%% ========== FIGURE 1: FILE 1 ANALYSIS ==========
figure('Position', [100, 100, 1200, 800]);

% Time domain - File 1 (TOP)
subplot(2, 1, 1);
plot(t1 * 1000, data1, 'b-', 'LineWidth', 1.5);
grid on;
xlabel('Time (ms)', 'FontSize', 11);
ylabel('Amplitude', 'FontSize', 11);
title('File 1 - Time Domain', 'FontSize', 12, 'FontWeight', 'bold');
xlim([0, max(t1) * 1000]);

% Frequency domain - File 1 (BOTTOM)
subplot(2, 1, 2);
plot(f1, mag1_dB, 'b-', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (Hz)', 'FontSize', 11);
ylabel('Magnitude (dB)', 'FontSize', 11);
title('File 1 - Frequency Spectrum', 'FontSize', 12, 'FontWeight', 'bold');
xlim([0, 20000]);

sgtitle('File 1: Input Signal Analysis', 'FontSize', 14, 'FontWeight', 'bold');

%% ========== FIGURE 2: FILE 2 ANALYSIS ==========
figure('Position', [150, 150, 1200, 800]);

% Time domain - File 2 (TOP)
subplot(2, 1, 1);
plot(t2 * 1000, data2, 'r-', 'LineWidth', 1.5);
grid on;
xlabel('Time (ms)', 'FontSize', 11);
ylabel('Amplitude', 'FontSize', 11);
title('File 2 - Time Domain', 'FontSize', 12, 'FontWeight', 'bold');
xlim([0, max(t2) * 1000]);

% Frequency domain - File 2 (BOTTOM)
subplot(2, 1, 2);
plot(f2, mag2_dB, 'r-', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (Hz)', 'FontSize', 11);
ylabel('Magnitude (dB)', 'FontSize', 11);
title('File 2 - Frequency Spectrum', 'FontSize', 12, 'FontWeight', 'bold');
xlim([0, 20000]);

sgtitle('File 2: Filtered Signal Analysis', 'FontSize', 14, 'FontWeight', 'bold');

%% ========== FIGURE 3: DIRECT COMPARISON ==========
figure('Position', [200, 200, 1200, 800]);

% Time domain comparison (TOP)
subplot(2, 1, 1);
plot(t1 * 1000, data1, 'b-', 'LineWidth', 1.5);
hold on;
plot(t2 * 1000, data2, 'r-', 'LineWidth', 1.5);
grid on;
xlabel('Time (ms)', 'FontSize', 11);
ylabel('Amplitude', 'FontSize', 11);
title('Time Domain Comparison', 'FontSize', 12, 'FontWeight', 'bold');
legend('File 1 (Input)', 'File 2 (Filtered)', 'Location', 'best');

% Frequency domain comparison (BOTTOM)
subplot(2, 1, 2);
plot(f1, mag1_dB, 'b-', 'LineWidth', 1.5);
hold on;
plot(f2, mag2_dB, 'r-', 'LineWidth', 1.5);
grid on;
xlabel('Frequency (Hz)', 'FontSize', 11);
ylabel('Magnitude (dB)', 'FontSize', 11);
title('Frequency Spectrum Comparison', 'FontSize', 12, 'FontWeight', 'bold');
legend('File 1 (Input)', 'File 2 (Filtered)', 'Location', 'best');
xlim([0, 20000]);

sgtitle('Input vs Filtered Signal Comparison', 'FontSize', 14, 'FontWeight', 'bold');

%% ========== DISPLAY STATISTICS ==========
fprintf('\n========================================\n');
fprintf('       24-BIT AMPLITUDE ANALYSIS        \n');
fprintf('========================================\n');
fprintf('Valid Range: 0x800000 to 0x7FFFFF\n');
fprintf('            (%d to %d decimal)\n', min_valid, max_valid);
fprintf('Total Dynamic Range: %d (%.2f dB)\n', dynamic_range_total, 20*log10(dynamic_range_total));

fprintf('\n--- FILE 1 (Input Signal) ---\n');
fprintf('Max Value (Dec): %d (0x%s)\n', max1_raw, dec2hex(max1_raw + (max1_raw<0)*2^24, 6));
fprintf('Min Value (Dec): %d (0x%s)\n', min1_raw, dec2hex(min1_raw + (min1_raw<0)*2^24, 6));
fprintf('Peak-to-Peak:    %d\n', pp1_raw);
fprintf('Dynamic Range Usage: %.2f%%\n', usage1_percent);
fprintf('Peak Level: %.2f dB FS\n', 20*log10(max(abs([max1_raw, min1_raw]))/max_valid));

fprintf('\n--- FILE 2 (Filtered Signal) ---\n');
fprintf('Max Value (Dec): %d (0x%s)\n', max2_raw, dec2hex(max2_raw + (max2_raw<0)*2^24, 6));
fprintf('Min Value (Dec): %d (0x%s)\n', min2_raw, dec2hex(min2_raw + (min2_raw<0)*2^24, 6));
fprintf('Peak-to-Peak:    %d\n', pp2_raw);
fprintf('Dynamic Range Usage: %.2f%%\n', usage2_percent);
fprintf('Peak Level: %.2f dB FS\n', 20*log10(max(abs([max2_raw, min2_raw]))/max_valid));

fprintf('\n========================================\n');
fprintf('           GENERAL INFORMATION          \n');
fprintf('========================================\n');
fprintf('Sampling frequency: %d Hz\n', fs);
fprintf('Number of samples File 1: %d\n', length(data1));
fprintf('Number of samples File 2: %d\n', length(data2));
fprintf('Recording time File 1: %.2f ms\n', length(data1) * T * 1000);
fprintf('Recording time File 2: %.2f ms\n', length(data2) * T * 1000);
fprintf('Frequency resolution: %.2f Hz\n', fs / N);

fprintf('\n--- STATISTICAL PARAMETERS ---\n');
fprintf('File 1 - Min: %.4f, Max: %.4f, RMS: %.4f\n', min(data1), max(data1), rms(data1));
fprintf('File 2 - Min: %.4f, Max: %.4f, RMS: %.4f\n', min(data2), max(data2), rms(data2));

fprintf('\n--- AMPLITUDE REDUCTION ---\n');
fprintf('Peak reduction: %.2f dB\n', 20*log10(max(abs([max1_raw, min1_raw]))/max(abs([max2_raw, min2_raw]))));
fprintf('RMS reduction: %.2f dB\n', 20*log10(rms(data1)/rms(data2)));

% Save results (optional)
%save('audio_analysis_results.mat', 'data1', 'data2', 'fft1', 'fft2', 'fs', 't1', 't2', 'f1', 'f2', 'data1_raw', 'data2_raw');
%fprintf('\nResults saved to file: audio_analysis_results.mat\n');