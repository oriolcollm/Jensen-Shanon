function findFixedPoints_noToolbox()
    % Parámetros del sistema
    param = [0, 1];

    % Malla de puntos iniciales
    [X0, Y0] = meshgrid(linspace(-2, 2, 5), linspace(-2, 2, 5));
    candidates = [X0(:), Y0(:)];
    fixedPoints = [];

    for i = 1:size(candidates, 1)
        x = candidates(i, :)';
        for iter = 1:500
            v = flipSystem(x, param);
            x_new = x - 0.05 * v;  % Paso pequeño hacia el equilibrio
            if norm(x_new - x) < 1e-4
                break;
            end
            x = x_new;
        end
        % Guardar si es nuevo
        if isempty(fixedPoints) || all(vecnorm(fixedPoints - x) > 1e-2)
            fixedPoints = [fixedPoints, x];
        end
    end

    % Visualización
    figure; hold on;
    plotVectorField(param);
    scatter(fixedPoints(1,:), fixedPoints(2,:), 100, 'r', 'filled');
    title('Punts fixos aproximats (descens de gradient)');
    xlabel('x'); ylabel('y'); axis equal;
    hold off;

    % Imprimir coordenades
    disp('Coordenades dels punts fixos trobats:');
    disp(fixedPoints');
end

function dy = flipSystem(v, param)
    x = v(1); y = v(2);
    dx = - (3*x^2 - 2*y^2 - 2*x + param(1) + 4*x^3);
    dy_ = - (-4*x*y + param(2) + 4*y^3);
    dy = [dx; dy_];
end

function plotVectorField(param)
    [X, Y] = meshgrid(linspace(-2, 2, 25), linspace(-2, 2, 25));
    U = - (3*X.^2 - 2*Y.^2 - 2*X + param(1) + 4*X.^3);
    V = - (-4*X.*Y + param(2) + 4*Y.^3);
    quiver(X, Y, U, V, 'k');
end

