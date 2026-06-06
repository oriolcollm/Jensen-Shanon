function PlotHistogram_LastTime()

    % Cargar resultados
    load('ML_LastTime_Results.mat');

    % Nombres de modelos
    ModelNames = {'LDA', 'SVM', 'NeuralNet'};

    % Crear figura
    figure;

    % Histograma para cada modelo
    for i = 1:3

        subplot(1,3,i)

        histogram(ML_LastTime(:,i), 15)

        title(ModelNames{i})
        xlabel('Mutual Information')
        ylabel('Frequency')

    end

    sgtitle('Histogramas de ML usando únicamente el último tiempo')

end