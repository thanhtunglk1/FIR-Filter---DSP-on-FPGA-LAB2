% Đọc file âm thanh và chuyển đổi sang hex dạng số có dấu bù 2
% Tần số lấy mẫu: 48kHz
% Định dạng: 24-bit signed (bù 2) - 6 ký tự hex

clear all;
close all;
clc;

%% Cấu hình
target_fs = 48000;  % Tần số lấy mẫu mục tiêu (48kHz)
input_file = 'E:/Điện tử - Viễn thông/Tự chọn viễn thông/DSA_FPGA/fir_filter-main/samples/audio.wav';  % Tên file đầu vào
output_file = 'E:/virtual_machine/Mount/DSP_on_FPGA_Copy/filter_test/99_doc/audio_samp_hex.txt';  % Tên file đầu ra

%% Đọc file âm thanh
try
    [audio_data, original_fs] = audioread(input_file);
    fprintf('Đọc file thành công: %s\n', input_file);
    fprintf('Tần số lấy mẫu gốc: %d Hz\n', original_fs);
    fprintf('Số kênh: %d\n', size(audio_data, 2));
    fprintf('Số mẫu: %d\n', size(audio_data, 1));
catch
    error('Không thể đọc file âm thanh. Vui lòng kiểm tra tên file.');
end

%% Chuyển sang mono nếu là stereo
if size(audio_data, 2) > 1
    audio_data = mean(audio_data, 2);
    fprintf('Đã chuyển đổi sang mono\n');
end

%% Resample nếu tần số khác 48kHz
if original_fs ~= target_fs
    audio_data = resample(audio_data, target_fs, original_fs);
    fprintf('Đã resample từ %d Hz sang %d Hz\n', original_fs, target_fs);
end

%% Chuẩn hóa và chuyển đổi sang 24-bit signed integer (bù 2)
% Giá trị audio thường trong khoảng [-1, 1]
% Chuyển sang 24-bit signed integer: -8388608 (0x800000) đến 8388607 (0x7FFFFF)

% Giới hạn giá trị trong [-1, 1]
audio_data = max(min(audio_data, 1), -1);

% Chuyển sang 24-bit signed integer
max_24bit = 2^23 - 1;  % 8388607
audio_int24 = round(audio_data * max_24bit);

%% Xử lý số âm theo bù 2 (two's complement)
% Số dương: giữ nguyên (0x000000 đến 0x7FFFFF)
% Số âm: chuyển sang bù 2 (0x800000 đến 0xFFFFFF)
audio_int24_unsigned = audio_int24;
negative_mask = audio_int24 < 0;
audio_int24_unsigned(negative_mask) = 2^24 + audio_int24(negative_mask);

%% Ghi ra file text với định dạng hex 6 ký tự (bù 2)
fid = fopen(output_file, 'w');
if fid == -1
    error('Không thể tạo file đầu ra');
end

fprintf('Đang ghi file hex (dạng bù 2)...\n');

% Ghi từng mẫu dưới dạng hex 6 ký tự
for i = 1:length(audio_int24_unsigned)
    % Chuyển sang hex 6 ký tự (24 bit bù 2)
    hex_value = dec2hex(audio_int24_unsigned(i), 6);
    fprintf(fid, '%s\n', hex_value);
    
    % Hiển thị tiến trình
    if mod(i, 10000) == 0
        fprintf('Đã xử lý %d/%d mẫu (%.1f%%)\n', i, length(audio_int24_unsigned), i/length(audio_int24_unsigned)*100);
    end
end

fclose(fid);

%% Thông tin kết quả
fprintf('\n=== Hoàn thành ===\n');
fprintf('File đầu ra: %s\n', output_file);
fprintf('Số mẫu đã ghi: %d\n', length(audio_int24_unsigned));
fprintf('Thời lượng: %.2f giây\n', length(audio_int24_unsigned)/target_fs);
fprintf('Định dạng: Hex 6 ký tự (24-bit signed, bù 2)\n');
fprintf('Tần số lấy mẫu: %d Hz\n', target_fs);

%% Hiển thị một vài mẫu và giải thích bù 2
fprintf('\n=== Ví dụ về định dạng bù 2 ===\n');
fprintf('Giá trị thập phân -> Hex (bù 2)\n');
fprintf('-----------------------------------\n');

% Hiển thị 10 mẫu đầu tiên
for i = 1:min(10, length(audio_int24))
    decimal_val = audio_int24(i);
    hex_val = dec2hex(audio_int24_unsigned(i), 6);
    
    if decimal_val >= 0
        fprintf('%10d -> %s (dương)\n', decimal_val, hex_val);
    else
        fprintf('%10d -> %s (âm, bù 2)\n', decimal_val, hex_val);
    end
end

fprintf('\nLưu ý:\n');
fprintf('- Số dương (0 đến 8388607): 0x000000 đến 0x7FFFFF\n');
fprintf('- Số âm (-8388608 đến -1): 0x800000 đến 0xFFFFFF\n');
fprintf('- 0x800000 = -8388608 (giá trị âm nhỏ nhất)\n');
fprintf('- 0xFFFFFF = -1\n');
fprintf('- 0x000000 = 0\n');
fprintf('- 0x7FFFFF = 8388607 (giá trị dương lớn nhất)\n');