function dot_x = dinamica_nl(x, u, p)
% Punto 5 (C): dinamica non lineare della sospensione, x = [z; v].
% p: struct con i parametri di parametri.m (m, b, k, beta, eta, v0, g)

% smorzatore non lineare c(v)
c_v = p.b + p.beta*(x(2)/p.v0)^2 + p.beta*p.eta*sin(p.eta*x(2)/p.v0)^2;

dot_x = zeros(2,1);

dot_x(1) = x(2);

dot_x(2) = - p.g - p.k/p.m*x(1) - c_v/p.m*x(2) + 1/p.m*u;
end
