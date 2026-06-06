function plot_2Dlandscape_1(param)




U=@(x,y, param) x.^4+y.^4-2*x.*y.^2+param(1)*x+x.^3-x.^2+param(2)*y;



x1=linspace(-2,2,500);
y1=linspace(-2,2,500);
[X,Y] = meshgrid(x1,y1);
Z= U(X,Y,param);


[Min,Sad,Max, icond, icondS]=Critical_points_flip(param);

hold on; 

for j=1:size(Sad,1)
    [~,c2]=contour(X,Y,Z,[U(Sad(j,1), Sad(j,2),param), U(Sad(j,1), Sad(j,2),param)],'LineWidth',2, 'LineColor', 'k' );
    scatter3(Sad(j,1),Sad(j,2),35,'k', 'filled');
end
if ~isempty(Max)
    scatter3( Max(:,1),Max(:,2),70,'r', 'filled');
end

mod= @(t,y) fliplandscape_bis(t,y,param);
modR= @(t,y) -fliplandscape_bis(t,y,param);

PhasePlane(mod ,[0,10],icond, 'Xlim', [-2,2], 'Ylim',[-2,2], 'scale',1,...
    'params',param, 'color', 'r', 'linewidth', 1.5, 'Arrows', true,...
    'ArrowHeads', false, 'ArrowSize', 1, 'index', 20, 'intensity', 1);
PhasePlane(modR ,[0,10],icondS, 'Xlim', [-2,2], 'Ylim',[-2,2], 'scale',1,...
    'params',param, 'color', 'b', 'linewidth', 1.5, 'Arrows', false,...
    'ArrowHeads', false, 'ArrowSize', 3, 'index', 20, 'intensity', 1);

Coloursf={[205,0,207]/255,[255,192,0]/255, [112, 173, 71]/255};

Min=sortrows(Min,1);
for i=1:size(Min,1)
    scatter(Min(i,1),Min(i,2), 100,Coloursf{i}, 'filled');
end

xlim([-2,2])
ylim([-2,2])

end



function dy=fliplandscape(t,y,param)

dy= - [3*y(1,:).^2-2*y(2,:).^2-2*y(1,:)+param(1)+4*y(1,:).^3;...
    -2*2*y(1,:).*y(2,:)+param(2)+4*y(2,:).^3];

end

function dy=fliplandscape_bis(t,y,param)

dy= - [3*y(1).^2-2*y(2).^2-2*y(1)+param(1)+4*y(1).^3;...
    -2*2*y(1).*y(2)+param(2)+4*y(2).^3];

end





