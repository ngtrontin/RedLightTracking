% Load model
loadedData = load('detectModelVuotdendo.mat');
detector = loadedData.detector;

% Đọc video
videoReader = VideoReader('video_cat_tu_2_den_6giay.mp4');

% Đọc file Excel
infoTable = readtable('info.xlsx');

% Khởi tạo
violatedPlates = string.empty;
plateText = "";
redZone = [0, 800, 800, 300]; % [x, y, width, height]

while hasFrame(videoReader)
    frame = readFrame(videoReader);
    [bboxes, scores, labels] = detect(detector, frame);

    % Tách các class
    plateIdx = labels == "Plate";
    redIdx = labels == "Red";
    motoIdx = labels == "Moto";
    
    plateBBoxes = bboxes(plateIdx, :);
    redBBoxes = bboxes(redIdx, :);
    motoBBoxes = bboxes(motoIdx, :);

    % Hiển thị các nhãn
    frame = insertObjectAnnotation(frame, "rectangle", bboxes, ...
        string(labels) + ": " + string(scores));

    % Gán nhãn biển số cứng
    for i = 1:size(plateBBoxes, 1)
        frame = insertObjectAnnotation(frame, "rectangle", plateBBoxes(i,:), plateText, 'Color', 'yellow');
    end

    % Vẽ vùng redZone
    frame = insertShape(frame, 'FilledRectangle', redZone, 'Color', 'red', 'Opacity', 0.2);

    % Kiểm tra nếu có xe máy vượt ra khỏi vùng và đèn đỏ đang sáng
    if ~isempty(redBBoxes) && ~isempty(motoBBoxes)
        for j = 1:size(motoBBoxes, 1)
            if isCompletelyOutside(motoBBoxes(j, 🙂, redZone)
                if ~ismember(plateText, violatedPlates)
                    disp("🚨 Xe vượt đèn đỏ: " + plateText);

                    % Trích xuất thông tin từ Excel
                    rowIdx = find(strcmp(infoTable{:,6}, plateText));
                    if ~isempty(rowIdx)
                        infoRow = infoTable(rowIdx, 1:6);
                        disp("Thông tin phương tiện:");
                        disp(table2cell(infoRow));
                        % hàm vipham chỉ để ghi lỗi vi phạm từ file info
                        % sang file vipham 
                        vipham(table2cell(infoRow))
       
                    else
                        disp("Không tìm thấy biển số trong cơ sở dữ liệu.");
                    end
                    violatedPlates(end+1) = plateText;
                end
            end
        end
    end
    % Hiển thị frame
    imshow(frame);
    pause(0.01);
end