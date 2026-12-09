% Đọc video đầu vào
videoFile = '6527498798792.mp4'; % Thay đổi tên file nếu cần
videoReader = VideoReader(videoFile);

% Tạo đối tượng VideoWriter để ghi video đã cắt
outputFile = 'output_video.mp4'; % Tên video output
videoWriter = VideoWriter(outputFile, 'MPEG-4'); % Định dạng video
open(videoWriter); % Mở để ghi

% Đặt thời gian bắt đầu và kết thúc
startTime = 13; % giây
endTime = 23;   % giây

% Đọc và ghi lại các frame từ giây 13 đến 23
while hasFrame(videoReader)
    currentTime = videoReader.CurrentTime; % Thời gian hiện tại trong video
    
    % Nếu thời gian hiện tại nằm trong khoảng từ 13s đến 23s
    if currentTime >= startTime && currentTime <= endTime
        frame = readFrame(videoReader); % Đọc frame hiện tại
        writeVideo(videoWriter, frame); % Ghi frame vào video mới
    elseif currentTime > endTime
        break; % Dừng khi đã qua giây 23
    else
        readFrame(videoReader); % Bỏ qua các frame trước giây 13
    end
end

% Đóng videoWriter để lưu file
close(videoWriter);

disp('Cắt video thành công!');
