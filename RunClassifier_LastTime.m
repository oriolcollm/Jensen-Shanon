function [ML_LastTime, Summary_LastTime, ParamDictionary] = RunClassifier_LastTime()
Results=0;
    load('Results.mat');

    NumCells  = size(Results, 3);
    NumParams = size(Results, 4);

    trainRatio = 0.75;
    NumRepeats = 100;
    NumModels = 3;

    ML_LastTime = zeros(NumRepeats, NumModels);

    ParamDictionary = table((1:NumParams)', P1(:), P2(:), ...
        'VariableNames', {'Index_n', 'P1', 'P2'});

    parfor rep = 1:NumRepeats

        DataTrain = [];
        LabelsTrain = [];
        DataTest = [];
        LabelsTest = [];

        for n = 1:NumParams

            C1 = squeeze(Results(:, end, :, n));
            Data = C1';

            Labels = n * ones(NumCells, 1);

            idx = randperm(NumCells);
            numTrain = round(trainRatio * NumCells);

            idxTrain = idx(1:numTrain);
            idxTest = idx(numTrain+1:end);

            DataTrain = [DataTrain; Data(idxTrain, :)];
            LabelsTrain = [LabelsTrain; Labels(idxTrain)];

            DataTest = [DataTest; Data(idxTest, :)];
            LabelsTest = [LabelsTest; Labels(idxTest)];
        end

        for model_type = 1:NumModels
            ML_LastTime(rep, model_type) = LocalTrainClassifier( ...
                DataTrain, LabelsTrain, DataTest, LabelsTest, model_type, NumParams);
        end

        fprintf('Last time -> repetición %d/%d completada\n', rep, NumRepeats);
    end

    ModelNames = {'LDA'; 'SVM'; 'NeuralNet'};

    Summary_LastTime = table(ModelNames, ...
        mean(ML_LastTime,1)', ...
        std(ML_LastTime,0,1)', ...
        'VariableNames', {'Model','Mean_ML','Std_ML'});

    disp(Summary_LastTime)

    save('ML_LastTime_Results.mat', 'ML_LastTime', 'Summary_LastTime', 'ParamDictionary');

end


function ML = LocalTrainClassifier(DataTrain, LabelsTrain, DataTest, LabelsTest, model_type, NumParams)

    switch model_type
        case 1
            Mdl = fitcdiscr(DataTrain, LabelsTrain, 'DiscrimType', 'pseudoLinear');
        case 2
            Mdl = fitcecoc(DataTrain, LabelsTrain);
        case 3
            Mdl = fitcnet(DataTrain, LabelsTrain);
    end

    ML = LocalPrediction(Mdl, DataTest, LabelsTest, NumParams);

end


function infoML = LocalPrediction(Mdl, Data, TrueLabels, NumParams)

    labels = predict(Mdl, Data);

    cnfm = confusionmat(TrueLabels, round(labels), 'Order', 1:NumParams);
    cnfm1 = cnfm / size(Data,1);

    sumRows = repmat(sum(cnfm1,2), 1, NumParams);
    sumColumns = repmat(sum(cnfm1,1), NumParams, 1);

    L = log2(cnfm1 ./ (sumColumns .* sumRows));
    L(isinf(L)) = 0;
    L(isnan(L)) = 0;

    infoML = sum(cnfm1 .* L, 'all');

end