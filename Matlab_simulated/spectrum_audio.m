    % Hàm phân tích phổ tần số của file audio từ 0-20kHz bằng FFT
    % Input: audioFilePath - đường dẫn đến file audio (ví dụ: 'audio.mp3')
    clear all; close all; clc;
    audioFilePath = 'E:/Điện tử - Viễn thông/Tự chọn viễn thông/DSA_FPGA/fir_filter-main/samples/audio.wav'
    % Kiểm tra file có tồn tại không
    if ~isfile(audioFilePath)
        error('File không tồn tại: %s', audioFilePath);
    end
    
    % Đọc file audio
    fprintf('Đang đọc file: %s\n', audioFilePath);
    [y, Fs] = audioread(audioFilePath);
    
    % Nếu audio là stereo, chuyển về mono bằng cách lấy trung bình
    if size(y, 2) > 1
        y = mean(y, 2);
        fprintf('Chuyển đổi từ stereo sang mono\n');
    end
    
    % Thông tin về audio
    duration = length(y) / Fs;
    fprintf('Tần số lấy mẫu: %d Hz\n', Fs);
    fprintf('Độ dài audio: %.2f giây\n', duration);
    fprintf('Số mẫu: %d\n', length(y));
    
    % Thực hiện FFT
    N = length(y);
    Y = fft(y);
    
    % Tính biên độ phổ (chỉ lấy nửa đầu do tính đối xứng)
    P2 = abs(Y/N);
    P1 = P2(1:N/2+1);
    P1(2:end-1) = 2*P1(2:end-1);
    
    % Tạo vector tần số
    f = Fs*(0:(N/2))/N;
    
    % Giới hạn phạm vi hiển thị từ 0-20kHz
    maxFreq = 20000; % 20kHz
    idx = f <= maxFreq;
    f_display = f(idx);
    P1_display = P1(idx);
    
    % Vẽ đồ thị phổ tần số
    figure('Name', 'Phân tích phổ tần số bằng FFT', 'NumberTitle', 'off');
    
    % Subplot 1: Biên độ tuyến tính
    subplot(2,1,1);
    plot(f_display, P1_display, 'b', 'LineWidth', 1);
    title('Phổ tần số (Biên độ tuyến tính)');
    xlabel('Tần số (Hz)');
    ylabel('Biên độ');
    grid on;
    xlim([0 maxFreq]);
    
    % Subplot 2: Biên độ dB (thang logarit)
    subplot(2,1,2);
    P1_dB = 20*log10(P1_display + eps); % Thêm eps để tránh log(0)
    plot(f_display, P1_dB, 'r', 'LineWidth', 1);
    title('Phổ tần số (Biên độ dB)');
    xlabel('Tần số (Hz)');
    ylabel('Biên độ (dB)');
    grid on;
    xlim([0 maxFreq]);
    
    % Tìm các tần số có biên độ lớn nhất
    [peaks, locs] = findpeaks(P1_display, 'SortStr', 'descend', 'NPeaks', 5);
    fprintf('\n=== Top 5 tần số có biên độ lớn nhất ===\n');
    for i = 1:min(5, length(peaks))
        fprintf('%d. Tần số: %.2f Hz, Biên độ: %.4f\n', i, f_display(locs(i)), peaks(i));
    end
    
    % Tính năng lượng trong các dải tần
    bands = [0 250; 250 500; 500 2000; 2000 4000; 4000 8000; 8000 20000];
    bandNames = {'0-250Hz', '250-500Hz', '500Hz-2kHz', '2-4kHz', '4-8kHz', '8-20kHz'};
    
    fprintf('\n=== Năng lượng theo dải tần ===\n');
    for i = 1:size(bands, 1)
        bandIdx = f_display >= bands(i,1) & f_display <= bands(i,2);
        bandEnergy = sum(P1_display(bandIdx).^2);
        fprintf('%s: %.4f\n', bandNames{i}, bandEnergy);
    end
