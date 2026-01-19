% Chuyển đổi file hex dạng bù 2 sang tín hiệu audio và hiển thị
% Hiển thị tín hiệu thời gian và phổ tần số
% Định dạng đầu vào: 24-bit signed (bù 2) - 6 ký tự hex

clear all;
close all;
clc;

%% Cấu hình
fs = 48000;  % Tần số lấy mẫu (48kHz)
input_hex_file = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/99_doc/audio_filter.txt';  % File hex đầu vào (bù 2)
output_audio_file = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/99_doc/reconstructed_audio.wav';  % File audio đầu ra

%% Đọc file hex
try
    fid = fopen(input_hex_file, 'r');
    if fid == -1
        error('Không thể mở file hex');
    end
    
    fprintf('Đang đọc file hex (định dạng bù 2)...\n');
    hex_data = textscan(fid, '%s');
    fclose(fid);
    
    hex_strings = hex_data{1};
    num_samples = length(hex_strings);
    fprintf('Đã đọc %d mẫu từ file\n', num_samples);
catch
    error('Lỗi khi đọc file hex. Vui lòng kiểm tra file.');
end

%% Chuyển đổi hex sang giá trị số (xử lý bù 2)
fprintf('Đang chuyển đổi hex (bù 2) sang audio...\n');
audio_int24 = zeros(num_samples, 1);

for i = 1:num_samples
    % Chuyển hex string sang số unsigned
    hex_value = hex2dec(hex_strings{i});
    
    % Xử lý bù 2: nếu bit cao nhất = 1 (>= 0x800000) thì là số âm
    if hex_value >= 2^23  % >= 8388608 (0x800000)
        % Số âm: chuyển từ bù 2 về giá trị âm
        audio_int24(i) = hex_value - 2^24;
    else
        % Số dương: giữ nguyên
        audio_int24(i) = hex_value;
    end
    
    % Hiển thị tiến trình
    if mod(i, 10000) == 0
        fprintf('Đã xử lý %d/%d mẫu (%.1f%%)\n', i, num_samples, i/num_samples*100);
    end
end

%% Normalize về [-1, 1]
max_24bit = 2^23 - 1;  % 8388607
audio_data = double(audio_int24) / max_24bit;

% Đảm bảo giá trị trong khoảng [-1, 1]
audio_data = max(min(audio_data, 1), -1);

fprintf('Chuyển đổi hoàn tất!\n');

%% Hiển thị một vài mẫu để kiểm tra
fprintf('\n=== Kiểm tra chuyển đổi bù 2 ===\n');
fprintf('Hex (bù 2) -> Thập phân -> Normalized\n');
fprintf('---------------------------------------------\n');
for i = 1:min(10, num_samples)
    fprintf('%s -> %10d -> %8.5f\n', hex_strings{i}, audio_int24(i), audio_data(i));
end

%% Lưu file audio
audiowrite(output_audio_file, audio_data, fs);
fprintf('\nĐã lưu file audio: %s\n', output_audio_file);

%% Tính toán phổ tần số
fprintf('Đang tính toán phổ tần số...\n');

% Sử dụng FFT
N = length(audio_data);
Y = fft(audio_data);

% Tính magnitude spectrum (chỉ lấy nửa đầu vì đối xứng)
P2 = abs(Y/N);
P1 = P2(1:floor(N/2)+1);
P1(2:end-1) = 2*P1(2:end-1);

% Vector tần số
f = fs*(0:(floor(N/2)))/N;

% Chuyển sang dB
P1_dB = 20*log10(P1 + eps);  % eps để tránh log(0)

%% Tạo vector thời gian
t = (0:N-1) / fs;
duration = N / fs;

fprintf('Thời lượng audio: %.2f giây\n', duration);

%% Hiển thị đồ thị
figure('Name', 'Audio Signal Analysis (Two''s Complement)', 'Position', [100, 100, 1200, 800]);

% Subplot 1: Tín hiệu thời gian
subplot(2, 1, 1);
plot(t, audio_data, 'b', 'LineWidth', 0.5);
grid on;
xlabel('Thời gian (s)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Biên độ', 'FontSize', 12, 'FontWeight', 'bold');
title('Tín hiệu âm thanh trong miền thời gian (từ 24-bit Signed Bù 2)', 'FontSize', 14, 'FontWeight', 'bold');
xlim([0, duration]);
ylim([-1.1, 1.1]);

% Thêm đường tham chiếu
hold on;
yline(0, '--k', 'LineWidth', 0.5, 'Alpha', 0.3);
hold off;

% Thêm thông tin
info_text = sprintf('Fs = %d Hz | Samples = %d | Duration = %.2f s | Format: 24-bit Signed', ...
    fs, N, duration);
text(0.02, 0.95, info_text, 'Units', 'normalized', ...
    'VerticalAlignment', 'top', 'BackgroundColor', 'white', ...
    'EdgeColor', 'black', 'FontSize', 10);

% Subplot 2: Phổ tần số (0-20kHz)
subplot(2, 1, 2);

% Tìm index tương ứng với 20kHz
idx_20k = find(f <= 20000, 1, 'last');
f_plot = f(1:idx_20k);
P1_plot = P1_dB(1:idx_20k);

plot(f_plot, P1_plot, 'r', 'LineWidth', 1);
grid on;
xlabel('Tần số (Hz)', 'FontSize', 12, 'FontWeight', 'bold');
ylabel('Magnitude (dB)', 'FontSize', 12, 'FontWeight', 'bold');
title('Phổ tần số (0 - 20 kHz)', 'FontSize', 14, 'FontWeight', 'bold');
xlim([0, 20000]);

% Đánh dấu các tần số quan trọng
hold on;
xline(1000, '--k', '1kHz', 'LineWidth', 1, 'Alpha', 0.3);
xline(5000, '--k', '5kHz', 'LineWidth', 1, 'Alpha', 0.3);
xline(10000, '--k', '10kHz', 'LineWidth', 1, 'Alpha', 0.3);
xline(15000, '--k', '15kHz', 'LineWidth', 1, 'Alpha', 0.3);
hold off;

% Tìm tần số có năng lượng cao nhất
[max_mag, max_idx] = max(P1_plot);
dominant_freq = f_plot(max_idx);
text(0.02, 0.95, sprintf('Tần số chủ đạo: %.1f Hz', dominant_freq), ...
    'Units', 'normalized', 'VerticalAlignment', 'top', ...
    'BackgroundColor', 'white', 'EdgeColor', 'black', 'FontSize', 10);

%% Thống kê
fprintf('\n=== Thống kê tín hiệu ===\n');
fprintf('Định dạng đầu vào: 24-bit Signed (Two''s Complement)\n');
fprintf('Giá trị trung bình: %.6f\n', mean(audio_data));
fprintf('Giá trị max: %.6f\n', max(audio_data));
fprintf('Giá trị min: %.6f\n', min(audio_data));
fprintf('Độ lệch chuẩn: %.6f\n', std(audio_data));
fprintf('RMS: %.6f\n', rms(audio_data));
fprintf('Tần số chủ đạo: %.1f Hz\n', dominant_freq);

% Phân tích giá trị integer
fprintf('\nPhân tích giá trị 24-bit:\n');
fprintf('Giá trị integer max: %d (0x%s)\n', max(audio_int24), dec2hex(max(audio_int24) + (max(audio_int24)<0)*2^24, 6));
fprintf('Giá trị integer min: %d (0x%s)\n', min(audio_int24), dec2hex(min(audio_int24) + (min(audio_int24)<0)*2^24, 6));

%% Phát âm thanh (tùy chọn)
fprintf('\nNhấn Enter để phát âm thanh, hoặc Ctrl+C để bỏ qua...\n');
pause;
sound(audio_data, fs);
fprintf('Đang phát âm thanh...\n');