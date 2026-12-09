% Load model
loadedData = load('detectModel.mat');
detector = loadedData.detector;

% Đọc video
videoFile = "C:\Users\LENOVO\Desktop\Matlab\RedLightTracking\6527498798792.mp4"; % Đường dẫn tới video
videoReader = VideoReader(videoFile);
stopLineY = 1100;
% Tạo đối tượng hiển thị video
while hasFrame(videoReader)
    I = readFrame(videoReader);
    [bboxes, scores, labels] = detect(detector, I);

    % Vẽ vùng dừng
    I = insertShape(I, 'Line', [0 stopLineY size(I,2) stopLineY], 'Color', 'yellow', 'LineWidth', 2);

    % Tìm đèn đỏ
    isRed = labels == "Red";
    redOn = any(isRed); % Có đèn đỏ trong frame

    % Tìm xe
    isVehicle = labels == "Car" | labels == "Moto";
    vehicleBBoxes = bboxes(isVehicle, :);

    % Kiểm tra xe có vượt vạch không
    for i = 1:size(vehicleBBoxes, 1)
        bottomY = vehicleBBoxes(i,2) + vehicleBBoxes(i,4);
        if redOn && bottomY > stopLineY
            I = insertText(I, [vehicleBBoxes(i,1), vehicleBBoxes(i,2)-20], 'ViPham', 'BoxColor', 'red');
            I = insertShape(I, 'Rectangle', vehicleBBoxes(i,:), 'Color', 'red', 'LineWidth', 3);
        else
            I = insertShape(I, 'Rectangle', vehicleBBoxes(i,:), 'Color', 'green', 'LineWidth', 2);
        end
    end

    % Hiển thị
    imshow(I);
    pause(0.05); % Giảm tốc độ phát
end

