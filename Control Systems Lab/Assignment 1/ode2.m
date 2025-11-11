function dydx=ODE(t,x)
    dydx=zeros(2,1);
    dydx(1)=x(2);
    dydx(2)=-x(1)-x(2);
end