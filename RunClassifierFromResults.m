function [ML_LastTime, ML_AllTimes, Summary_LastTime, Summary_AllTimes, ParamDictionary] = RunClassifierFromResults()

    %% Cargar datos
    load('Results.mat');

    %% Dimensiones
    NumTimes  = size(Results, 2);
    NumCells  = size(Results, 3);
    NumParams = size(Results, 4);

    trainRatio = 0.75;
    NumRepeats = 2;
    NumModels = 3;

    %% Matrices donde guardaremos los resultados
    ML_LastTime = zeros(NumRepeats, NumModels);
    ML_AllTimes = zeros(NumRepeats, NumModels);

    %% Diccionario índice n ↔ parámetros P1 y P2
    ParamDictionary = table((1:NumParams)', P1(:), P2(:), ...
        'VariableNames', {'Index_n', 'P1', 'P2'});

    disp('Diccionario de parámetros:')
    disp(ParamDictionary)

    %% EXPERIMENTO 1: todos los parámetros, último tiempo, 100 veces
    for rep = 1:NumRepeats

        DataTrain = [];
        LabelsTrain = [];
        DataTest = [];
        LabelsTest = [];

        for n = 1:NumParams

            C1 = squeeze(Results(:, end, :, n));   % 2 x NumCells
            Data = C1';                            % NumCells x 2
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
            ML_LastTime(rep, model_type) = TrainClassifier( ...
                DataTrain, LabelsTrain, DataTest, LabelsTest, model_type, NumParams);
        end
    end

    %% EXPERIMENTO 2: todos los parámetros, todos los tiempos, 100 veces
    for rep = 1:NumRepeats

        DataTrain = [];
        LabelsTrain = [];
        DataTest = [];
        LabelsTest = [];

        for n = 1:NumParams

            C1 = Results(:, :, :, n);              % 2 x NumTimes x NumCells

            % Convertimos la matriz de simulaciones a vector:
            % de 2 x NumTimes x NumCells
            % a (NumTimes * NumCells) x 2
            C1 = permute(C1, [2 3 1]);             % NumTimes x NumCells x 2
            Data = reshape(C1, [], 2);             % (NumTimes*NumCells) x 2

            Labels = n * ones(size(Data, 1), 1);

            idx = randperm(size(Data, 1));
            numTrain = round(trainRatio * size(Data, 1));

            idxTrain = idx(1:numTrain);
            idxTest = idx(numTrain+1:end);

            DataTrain = [DataTrain; Data(idxTrain, :)];
            LabelsTrain = [LabelsTrain; Labels(idxTrain)];

            DataTest = [DataTest; Data(idxTest, :)];
            LabelsTest = [LabelsTest; Labels(idxTest)];
        end

        for model_type = 1:NumModels
            ML_AllTimes(rep, model_type) = TrainClassifier( ...
                DataTrain, LabelsTrain, DataTest, LabelsTest, model_type, NumParams);
        end
    end

    %% Resumen de resultados
    ModelNames = {'LDA'; 'SVM'; 'NeuralNet'};

    Summary_LastTime = table(ModelNames, ...
        mean(ML_LastTime, 1)', std(ML_LastTime, 0, 1)', ...
        'VariableNames', {'Model', 'Mean_ML', 'Std_ML'});

    Summary_AllTimes = table(ModelNames, ...
        mean(ML_AllTimes, 1)', std(ML_AllTimes, 0, 1)', ...
        'VariableNames', {'Model', 'Mean_ML', 'Std_ML'});

    disp('Resumen ML usando último tiempo:')
    disp(Summary_LastTime)

    disp('Resumen ML usando todos los tiempos:')
    disp(Summary_AllTimes)

end


function ML = TrainClassifier(DataTrain, LabelsTrain, DataTest, LabelsTest, model_type, NumParams)

    switch model_type
        case 1
            Mdl = fitcdiscr(DataTrain, LabelsTrain, ...
                'DiscrimType', 'pseudoLinear');

        case 2
            Mdl = fitcecoc(DataTrain, LabelsTrain);

        case 3
            Mdl = fitcnet(DataTrain, LabelsTrain);

        otherwise
            error('model_type debe ser 1, 2 o 3');
    end

    ML = Prediction(Mdl, DataTest, LabelsTest, NumParams);

end


function infoML = Prediction(Mdl, Data, TrueLabels, NumParams)

    labels = predict(Mdl, Data);

    cnfm = confusionmat(TrueLabels, round(labels), ...
        'Order', 1:NumParams);

    cnfm1 = cnfm / size(Data, 1);

    sumRows = repmat(sum(cnfm1, 2), 1, NumParams);
    sumColumns = repmat(sum(cnfm1, 1), NumParams, 1);

    L = log2(cnfm1 ./ (sumColumns .* sumRows));

    L(isinf(L)) = 0;
    L(isnan(L)) = 0;

    infoML = sum(cnfm1 .* L, 'all');

end