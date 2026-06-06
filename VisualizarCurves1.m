function VisualizarCurves1()
    NumCells = 10;
    Parameters = [0, 1];
    InitialCondition = [0; 0];
    
    trajDet = EulerSim(Parameters, NumCells, InitialCondition, false);
    trajSto = EulerSim(Parameters, NumCells, InitialCondition, true);

    
    fixedPoints = findEquilibria(Parameters);

    
    figure; hold on;
    [X, Y] = meshgrid(linspace(-2, 2, 100), linspace(-2, 2, 100));
    Z = potentialLandscape(X, Y, Parameters);
    contour(X, Y, Z, 30, 'LineColor', [0.6 0.6 0.6]);
    scatter(fixedPoints(1,:), fixedPoints(2,:), 100, 'r', 'filled');
    for i = 1:NumCells
        xdet = reshape(trajDet(1,:,i), 1, []);
        ydet = reshape(trajDet(2,:,i), 1, []);
        plot(xdet, ydet, 'b');

        xsto = reshape(trajSto(1,:,i), 1, []);
        ysto = reshape(trajSto(2,:,i), 1, []);
        plot(xsto, ysto, 'g');
    end
    title('Landscape + Equilibris + Simulacions');
    legend({'Corbes de nivell', 'Punts fixos', 'Determinista', 'Estocàstica'});
    xlabel('x'); ylabel('y'); axis equal; grid on;
    hold off;
end

% ---------- Subfuncions ----------

function traj = EulerSim(param, NumCells, InitialCondition, isStochastic)
    dt = 1.e-3;
    sigma = 1.e-2;
    steps = 500;
    if isStochastic
        NoiseX = randn(steps, NumCells) * sqrt(2 * sigma * dt);
        NoiseY = randn(steps, NumCells) * sqrt(2 * sigma * dt);
    else
        NoiseX = zeros(steps, NumCells);
        NoiseY = zeros(steps, NumCells);
    end
    X = repmat(InitialCondition, 1, NumCells);
    traj = zeros(2, steps, NumCells);
    for t = 1:steps
        f = fliplandscape(X, param);
        X = X + dt * f + [NoiseX(t,:); NoiseY(t,:)];
        traj(:, t, :) = X;
    end
end

function dy = fliplandscape(y, param)
    x = y(1,:); y_ = y(2,:);
    dx = - (3*x.^2 - 2*y_.^2 - 2*x + param(1) + 4*x.^3);
    dy_ = - (-4*x.*y_ + param(2) + 4*y_.^3);
    dy = [dx; dy_];
end

function Z = potentialLandscape(X, Y, param)
    % No tenim una F(x,y) exacta, però podem usar un "pseudopotencial"
    Z = (X.^3 - X.^2 + param(1)*X + X.^4) + (2*X.*Y.^2 + param(2)*Y + Y.^4);
end

function fixedPoints = findEquilibria(param)
    [X0, Y0] = meshgrid(linspace(-2, 2, 5), linspace(-2, 2, 5));
    candidates = [X0(:), Y0(:)];
    fixedPoints = [];
    for i = 1:size(candidates,1)
        x = candidates(i, :)';
        for iter = 1:500
            v = fliplandscape(x, param);
            x_new = x - 0.05 * v;
            if norm(x_new - x) < 1e-4
                break;
            end
            x = x_new;
        end
        if isempty(fixedPoints) || all(vecnorm(fixedPoints - x) > 1e-2)
            fixedPoints = [fixedPoints, x];
        end
    end
end