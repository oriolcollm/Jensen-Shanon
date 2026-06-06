function simulateFlipMain()
    NumCells = 100;
    Parameters = [-2, 2];
    InitialCondition = [0; 0];
    figure;
    hold on;
    plot_2Dlandscape_1(Parameters)
    simulationsDet = EulerMaruyama(Parameters, NumCells, InitialCondition, false);
    plotSimulations(simulationsDet, 'Determinista');
    figure;
    hold on;
    plot_2Dlandscape_1(Parameters)
    simulationsSto = EulerMaruyama(Parameters, NumCells, InitialCondition, true);
    plotSimulations(simulationsSto, 'Estocàstica');
end
function simulations = EulerMaruyama(param, NumCells, InitialCondition, isStochastic)
    dt = 1.e-3;
    sigma = 1.e-2;
    steps = 5500;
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
        f = fliplandscape((t-1)*dt, X, param);
        X = X + dt * f + [NoiseX(t,:); NoiseY(t,:)];
        traj(:, t, :) = X;
    end
    simulations = traj;
end
function dy = fliplandscape(t, y, param)
    dy = - [3*y(1,:).^2 - 2*y(2,:).^2 - 2*y(1,:) + param(1) + 4*y(1,:).^3;
            -4*y(1,:).*y(2,:) + param(2) + 4*y(2,:).^3];
end
function plotSimulations(traj, titleText)
    hold on;
    NumCells = size(traj, 3);
    if strcmp(titleText,'Determinista')
       plot(squeeze(traj(1,:,1)), squeeze(traj(2,:,1)),'k');
    else
    for i = 1:NumCells
        plot(squeeze(traj(1,:,i)), squeeze(traj(2,:,i)));
    end
    end
    title(['Simulació ', titleText]);
    xlabel('x'); ylabel('y');
    axis equal;
    hold off;
end