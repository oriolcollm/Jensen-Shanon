function PlotHistogram_AllTimes()

    % Cargar resultados
    load('ML_AllTimes_Results.mat');

    % Nombres de modelos
    ModelNames = {'LDA', 'SVM', 'NeuralNet'};

    % Crear figura
    figure;

    % Histograma para cada modelo
    for i = 1:3

        subplot(1,3,i)

        histogram(ML_AllTimes(:,i), 15)

        title(ModelNames{i})
        xlabel('Mutual Information')
        ylabel('Frequency')

    end

    sgtitle('Histogramas de ML para cada clasificador')

end