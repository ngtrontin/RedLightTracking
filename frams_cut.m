% Load model
loadedData = load('detectModel.mat');
detector = loadedData.detector;

% Đọc video
videoFile = "C:\Users\LENOVO\Desktop\Matlab\RedLightTracking\6527498798792.mp4";
videoReader = VideoReader(videoFile);

% Định nghĩa vùng cấm (red zone)
redZone = [0, 1050, 1920, 100];  % Điều chỉnh nếu cần

while hasFrame(videoReader)
    I = readFrame(videoReader);
    [bboxes, scores, labels] = detect(detector, I);

    % Vẽ vùng cấm
    I = insertShape(I, 'FilledRectangle', redZone, 'Color', 'red', 'Opacity', 0.2);

    % Vẽ tất cả bounding boxes với label
    for i = 1:size(bboxes,1)
        labelStr = string(labels(i));
        color = 'cyan';  % Mặc định
        if labelStr == "Red"
            color = 'yellow';
        elseif labelStr == "Car" || labelStr == "Moto"
            color = 'green';
        elseif labelStr == "Plate"
            color = 'magenta';
        end
        I = insertShape(I, 'Rectangle', bboxes(i,:), 'Color', color, 'LineWidth', 2);
        I = insertText(I, [bboxes(i,1), bboxes(i,2)-20], labelStr, 'BoxColor', color);
    end

    % Tìm đèn đỏ
    isRed = labels == "Red";
    redOn = any(isRed);

    % Tìm xe
    isVehicle = labels == "Car" | labels == "Moto";
    vehicleBBoxes = bboxes(isVehicle, :);

    % Kiểm tra vi phạm nếu có đèn đỏ
    for i = 1:size(vehicleBBoxes, 1)
        if redOn && isCompletelyOutside(vehicleBBoxes(i,:), redZone)
            I = insertText(I, [vehicleBBoxes(i,1), vehicleBBoxes(i,2)-40], 'ViPham', 'BoxColor', 'red');
            I = insertShape(I, 'Rectangle', vehicleBBoxes(i,:), 'Color', 'red', 'LineWidth', 3);
        end
    end

    % Hiển thị
    imshow(I);
    pause(0.05);
end

