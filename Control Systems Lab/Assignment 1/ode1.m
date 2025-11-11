function dydx=ODE(t,y)
    zeta=0.5;
    omega=2;
    u=heaviside(t);
    dydx=zeros(2,1);
    dydx(1)=y(2);
    dydx(2)=-2*zeta*omega*y(2)-omega^2*y(1)+omega^2*u;
end