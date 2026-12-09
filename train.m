data = load("C:\Users\LENOVO\Desktop\Matlab\RedLightTracking\vuotdendo.mat");

classNames = {'Car', 'Moto', 'Plate', 'Red', 'Green'};
labelData = data.gTruth.LabelData.Variables;
imageFiles = data.gTruth.DataSource.Source;
trainingData = table(imageFiles, labelData(:,1), labelData(:,2), ...
    labelData(:,3),'VariableNames', [{'imageFilename'}, classNames]);

% Chia tỉ lệ data cho train 80% và valid là 20%
rng("default");
shuffledIndices = randperm(height(trainingData)); % trộn thứ tự dữ liệu
idx = floor(0.8 * length(shuffledIndices));

trainingIdx = 1:idx;
trainingDataTbl = trainingData(shuffledIndices(trainingIdx), :);
valIdx = idx+1:height(trainingData);
validationDataTbl = trainingData(shuffledIndices(valIdx), :);

imdsTrain = imageDatastore(trainingDataTbl{:,"imageFilename"});
bldsTrain = boxLabelDatastore(trainingDataTbl(:, classNames));


imdsValidation = imageDatastore(validationDataTbl{:,"imageFilename"});
bldsValidation = boxLabelDatastore(validationDataTbl(:,classNames));

trainingDataCombine = combine(imdsTrain,bldsTrain);
validationDataCombine = combine(imdsValidation,bldsValidation);

inputSize = [416 416 3];
rng("default")
trainingDataForEstimation = transform(trainingDataCombine,@(data)preprocessData(data,inputSize));
numAnchors = 6;

[anchors,meanIoU] = estimateAnchorBoxes(trainingDataForEstimation,numAnchors);

area = anchors(:, 1).*anchors(:,2);
[~,idx] = sort(area,"descend");
anchors = anchors(idx,:);
anchorBoxes = {anchors(1:3,:)
    anchors(4:6,:)};
detector = yolov4ObjectDetector("tiny-yolov4-coco",classNames,anchorBoxes,InputSize=inputSize);

augmentedTrainingData = transform(trainingDataCombine,@augmentData);

options = trainingOptions("adam", ...
    GradientDecayFactor=0.9, ...
    SquaredGradientDecayFactor=0.999, ...
    InitialLearnRate=0.001, ...
    LearnRateSchedule="none", ...
    MiniBatchSize=4, ...
    L2Regularization=0.0005, ...
    MaxEpochs=80, ...
    DispatchInBackground=true, ...
    ResetInputNormalization=false, ...
    Shuffle="every-epoch", ...
    VerboseFrequency=20, ...
    ValidationFrequency=1000, ...
    CheckpointPath=tempdir, ...
    ValidationData=validationDataCombine, ...
    OutputNetwork="best-validation-loss" ,...
    BatchNormalizationStatistics="moving", ...   
    Plots="training-progress");

[detector,info] = trainYOLOv4ObjectDetector(augmentedTrainingData,detector,options);
save("detectModelVuotdendo.mat", "detector", "info");

disp('Train done')






