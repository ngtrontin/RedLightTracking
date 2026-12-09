function vipham(resultInfo)
fileName = 'vipham.xlsx';
plateNumber = resultInfo{6};
violationType = "Vượt đèn đỏ";
violationTime = datetime('now');

% Gom lại thành 1 hàng mới
newRow = {plateNumber, violationType, violationTime, ...
          resultInfo{1}, resultInfo{2}, resultInfo{3}, resultInfo{4}, resultInfo{5}};

% Tạo bảng mới từ hàng đó
newRowTable = cell2table(newRow, 'VariableNames', ...
    {'PlateNumber', 'Violation', 'Time', 'Name', 'IDNumber', 'DateOfBirth', 'PhoneNumber', 'PlaceOfOrigin'});

% Kiểm tra file và ghi
fileName = 'vipham.xlsx';
if isfile(fileName)
    viPhamData = readtable(fileName);
else
    viPhamData = cell2table(cell(0,8), 'VariableNames', ...
        {'PlateNumber', 'Violation', 'Time', 'Name', 'IDNumber', 'DateOfBirth', 'PhoneNumber', 'PlaceOfOrigin'});
end
disp(viPhamData)
disp(newRowTable)
% Gộp và ghi lại file
viPhamData = [viPhamData; newRowTable];
writetable(viPhamData, fileName);
end