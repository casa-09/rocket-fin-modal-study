function out = cantilever_calcs(E, rho, b, h, L, P)
%CANTILEVER_CALCS  Hand calcs for a uniform rectangular cantilever beam.
%
%   out = cantilever_calcs(E, rho, b, h, L, P)
%
%   Inputs (SI units):
%     E    Young's modulus [Pa]
%     rho  density [kg/m^3]
%     b    width [m]
%     h    thickness, bending direction [m]
%     L    free length (clamp to tip) [m]
%     P    point load at the tip [N]
%
%   Output struct fields:
%     I          area moment of inertia [m^4]
%     EI         flexural rigidity [N*m^2]
%     mPerL      mass per unit length [kg/m]
%     k          tip stiffness 3EI/L^3 [N/m]
%     delta      tip deflection under P [m]
%     M_root     bending moment at the root [N*m]
%     sigma_max  max bending stress at the root [Pa]
%     f1         first bending natural frequency [Hz]
%
%   Assumes Euler-Bernoulli beam theory, perfectly fixed root,
%   small deflections, no added mass.

% TODO: write each line yourself from the study guide equations.
% Section properties
I     = (b.* h^3)/12;   
A     = b.*h;               % cross-section area
EI    = E.*I ;
mPerL = rho .* A ;           

% Statics: stiffness, deflection, stress
k         = (3 .* E .* I)/(L^3);           % 3*EI/L^3
delta     = P/k;           % P/k  (same as P*L^3/(3*E*I))
M_root    = P*L;           % P*L
sigma_max = (M_root *h)/(2*I);           % M*y/I with y = h/2

% Dynamics: first bending mode
beta1L = 1.875;         % first-mode eigenvalue for a cantilever
f1     = (beta1L^2/(2*pi)) * sqrt(EI/(mPerL*L^4));             

% results
out = struct('I',I,'EI',EI,'mPerL',mPerL,'k',k,'delta',delta, ...
             'M_root',M_root,'sigma_max',sigma_max,'f1',f1);

% Print a summary with units
fprintf('I         = %.3e m^4\n', I);
fprintf('EI        = %.3f N*m^2\n', EI);
fprintf('mass/len  = %.4f kg/m\n', mPerL);
fprintf('k (tip)   = %.2f N/m\n', k);
fprintf('delta     = %.2f mm\n', delta*1000);
fprintf('M_root    = %.3f N*m\n', M_root);
fprintf('sigma_max = %.2f MPa\n', sigma_max/1e6);
fprintf('f1        = %.1f Hz\n', f1);
end
