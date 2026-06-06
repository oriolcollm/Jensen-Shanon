function [min,sad,max, icond, icondS]=Critical_points_flip(param)
syms x y;

min = [];
sad = [];
max = [];

icond={};
icondS={};


eqns = [3*x^2-2*y^2-2*x+param(1)+4*x^3==0;...
    -2*2*x*y+param(2)+4*y^3==0];

[critpointsx,critpointsy] = vpasolve(eqns,[x,y]);
RealSol = find(sum(abs(imag(vpa([critpointsx,critpointsy]))),2)==0);
critpointsx = double(critpointsx(RealSol));
critpointsy = double(critpointsy(RealSol));

for i=1:numel(critpointsx)
    xaux = critpointsx(i);
    yaux = critpointsy(i);
    J=jacobian([3*x^2-2*y^2-2*x+param(1)+4*x^3, -2*2*x*y+param(2)+4*y^3]);
    mat=subs(J, [x,y], [xaux, yaux]);
    V=sort(eig(mat));
    p=[xaux yaux];
    if V(1)<0 
        if V(2)>0 
            sad = [sad;p];
            [EV,~] = eig(mat);
            icond{end+1} = p' + 0.005*double(EV(:,1))/norm(double(EV(:,1)));
            icond{end+1} = p' - 0.005*double(EV(:,1))/norm(double(EV(:,1)));
            icondS{end+1} = p' + 0.05*double(EV(:,2))/norm(double(EV(:,2)));
            icondS{end+1} = p' - 0.05*double(EV(:,2))/norm(double(EV(:,2)));
        else
            max = [max; p];
        end
    else 
        min = [min;p];
    end

end

%sad  = sortrows(sad,1);
%min = sortrows(min,1);

end
