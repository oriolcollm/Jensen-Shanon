function ML = TrainClassifier(DataTrain, LabelsTrain, DataTest, LabelsTest, model_type)

load ('Results.mat'...)
    
% Entrena un clasificador y calcula la información mutua (ML)
% Entradas:
%   DataTrain   - datos de entrenamiento
%   LabelsTrain - etiquetas de entrenamiento
%   DataTest    - datos de test
%   LabelsTest  - etiquetas de test
%   model_type  - 1 (LDA), 2 (SVM), 3 (fitcnet)
% Salida:
%   ML          - información mutua

    % Train classifier
    switch model_type
        case 1
            Mdl = fitcdiscr(DataTrain, LabelsTrain, 'discrimType', 'pseudoLinear'); % LDA
        case 2
            Mdl = fitcecoc(DataTrain, LabelsTrain); % SVM (multiclase)
        case 3
            Mdl = fitcnet(DataTrain, LabelsTrain); % Red neuronal (MLP)
        otherwise
            error('model_type debe ser 1 (LDA), 2 (SVM) o 3 (fitcnet)');
    end

    % Compute ML with equal weights
    ML = Prediction(Mdl, DataTest, LabelsTest);

    % Optimize weights
    % NumCond = numel(unique(LabelsTrain));
    % [x, fval] = fmincon(@(w) OptimizeWeights2(w,Mdl, DataTest, LabelsTest),...
    %     ones(1,NumCond)/NumCond,-eye(NumCond),zeros(NumCond,1),ones(1,NumCond),1);

end


function infoML = Prediction(Mdl, Data, TrueLabels)
    labels = predict(Mdl, Data);
    
    cnfm = confusionmat(TrueLabels, round(labels));
    cnfm1 = cnfm / size(Data,1);
    
    sumRows = repmat(sum(cnfm1,2), 1, size(cnfm,1));
    sumColumns = repmat(sum(cnfm1,1), size(cnfm,1), 1);
    
    L = log2(cnfm1 ./ (sumColumns .* sumRows));
    L(isinf(L)) = 0 * sumColumns(isinf(L));
    L(isnan(L)) = 0 * sumColumns(isnan(L));
    
    infoML = sum(cnfm1 .* L, 'all');
end


function I = OptimizeWeights2(w, Mdl, Data, TrueLabels)
    w = w(:);
    weights = repmat(w, 1, length(w));
    
    labels = predict(Mdl, Data);
    
    cnfm = confusionmat(TrueLabels, round(labels));
    cnfm2 = confusionmat(TrueLabels, round(labels)) ./ ...
            repmat(sum(cnfm,2), 1, size(cnfm,1)); % pshat|S
    
    cnfm1 = cnfm2 .* weights;
    
    sumRows = repmat(sum(cnfm1,2), 1, size(cnfm,1));
    sumColumns = repmat(sum(cnfm1,1), size(cnfm,1), 1);
    
    L = log2(cnfm1 ./ (sumColumns .* sumRows));
    L(isinf(L)) = 0 * sumColumns(isinf(L));
    L(isnan(L)) = 0 * sumColumns(isnan(L));
    
    I = -sum(cnfm1 .* L, 'all');
end