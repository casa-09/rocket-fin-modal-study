%% Week 3 Vibration Hand Calcs
% Rocket Fin Modal Study - Phase 1, Topic 3 (vibrations basics)
% Author: Casey Ayres
% Date:   Nov 11 2026
% Units: SI (m, N, kg, s, Hz)

clear; clc; close all;

%% Constants
in2m = 0.0254;   % inches -> meters

%% Example 1: Spring-mass warm-up
% Given: m = 0.5 kg, k = 400 N/m
% Find:  omega_n [rad/s], f_n [Hz], period T [s]
%        Then repeat with 4x the mass
m =0.5;
k=400;
omega_n = sqrt(k/m);

f_n = omega_n/(2*pi);
period = 1/f_n;

omega_n_4xMass = sqrt(k/(4*m));
f_n_4xMass = omega_n_4xMass/(2*pi);

fprintf('Example 1: Spring-mass warm-up\n')
fprintf('Natural angular frequency: %.3f rad/s\n', omega_n);
fprintf('Natural frequency: %.3f cycles/s\n', f_n);
fprintf('Period: %.3f s\n', period);

fprintf('Natural angular frequency 4x mass: %.3f rad/s\n', omega_n_4xMass);
fprintf('Natural frequency 4x mass: %.3f cycles/s\n\n', f_n_4xMass);


%% Example 2: Ruler with and without a tip mass
% Given: steel ruler from Week 2 (E = 200 GPa, rho = 7850 kg/m^3,
%        b = 25 mm, h = 0.8 mm, L = 250 mm)
% Find:  k = 3EI/L^3, ruler mass, effective mass (33/140 of ruler mass),
%        f1 from the spring-mass estimate
%        Compare to the exact beam f1 from Week 2
%        Then add a 10 g tip mass and find f1 again

E = 200e9; rho = 7850; b = 25e-3; h = 0.8e-3; L = 250e-3;
I = b*h^3/12; 
rulerMass = rho*b*h*L; 
effectiveMass = (33/140)*rulerMass;
k = 3*E*I/L^3;
f1Spring = fn(effectiveMass, k);
f1Beam = (1.875^2/(2*pi*L^2))*sqrt(E*I/(rho*b*h));

effectiveMass_10g = effectiveMass + 0.01;
f1_10g = fn(effectiveMass_10g,k);

fprintf('Example 2: Ruler with and without a tip mass\n')
fprintf('Ruler mass: %.3f kg, effective mass: %.3f kg, stiffness: %.3f N/m\n', rulerMass, effectiveMass, k);
fprintf('f1 spring mass estimate %.3f\n', f1Spring);
fprintf('f1 beam estimate %.3f\n', f1Beam);
fprintf('f1 plus tip mass %.3f\n\n', f1_10g);

%% Example 3: Fin frequency vs. sensor mass
% Given: 6061-T6 fin (E = 68.9 GPa, rho = 2700 kg/m^3),
%        b = 4 in, h = 1/16 in, L = 4.5 in
% Find:  k, fin mass, effective mass
%        f1 with a tip sensor mass of 0, 1, 2 and 3 g
%        % drop from the bare fin for each
E = 68.9 * 10^9;
rho = 2700;
 b = 4 *in2m;
 h = 1/16 *in2m;
 L = 4.5 *in2m;
 I = b*h^3/12;  

k =  (3 .* E .* I)/(L^3); 
finMass = rho*b*h*L;
effectiveFinMass = (33/140)*finMass;
sensorMasses = [0, 1, 2, 3] * 1e-3;

f1Fin = fn(effectiveFinMass, k);
f1WithSensors = fn(effectiveFinMass + sensorMasses, k);
percentDrop = 100 * (1 - f1WithSensors/f1Fin);

fprintf('Example 3: Fin frequency vs. sensor mass\n')
fprintf('Fin mass: %.3f kg, effective mass: %.3f kg, stiffness: %.3f N/m\n', finMass, effectiveFinMass, k);
fprintf('f1 spring mass estimate %.3f\n', f1Fin);
fprintf('f1 with tip sensor masses %.2f ', f1WithSensors);
fprintf('\n');
fprintf('Percent drop %.3f\n\n', percentDrop);

%% Example 4: Damping from a decay
% Given: two peaks one cycle apart, amplitudes 1.00 and 0.94
% Find:  log decrement delta, damping ratio zeta,
%        cycles to decay to 10%, and that time at ~99 Hz

delta = log(1/0.94);
zeta = delta / (2*pi);
fprintf('Example 4: Damping from a decay\n')

fprintf('log decrement delta %.3f\n', delta);
fprintf('damping ratio zeta %.3f \n\n', zeta);

%% Example 5: Higher bending modes of the fin
% Given: same fin as Example 3, beta*L = 1.875, 4.694, 7.855
% Find:  f1, f2, f3 from the beam formula
%        Which are below ~400 Hz?

I = (b*h^3)/12;
mPerL = rho * h *b;

f1 = fnBeam(1.875, E, I, mPerL, L);
f2 = fnBeam(4.694, E, I, mPerL, L);
f3 = fnBeam(7.855, E, I, mPerL, L);

fprintf('Example 5: Higher bending modes of the fin\n')
fprintf('f1: %.3f\n', f1);
fprintf('f2: %.3f\n', f2);
fprintf('f3: %.3f\n', f3);

function out = fn(mass, k)
    out = sqrt(k./mass) ./ (2*pi);
end

function out = fnBeam(beta_L, E, I, mPerL, L)
    out = (beta_L^2 ./ (2.*pi)) * sqrt((E.*I)/(mPerL.*L^4));   
end