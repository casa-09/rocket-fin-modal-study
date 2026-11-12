%% Week 2 Beam Bending Hand Calcs
% Rocket Fin Modal Study - Phase 1, Topic 2 (beam bending)
% Author: Casey Ayres
% Date:   Nov 10 2026
%
% Purpose: Work the Week 2 study guide examples with cantilever beam
% theory. These numbers are the sanity checks for the ruler test (Week 6)
% and the first Ansys modal results (Weeks 3-4).
%
% Units: SI throughout (m, N, Pa, kg). Convert inches at the input only.
%
% Uses: cantilever_calcs.m (must be in the same folder)

clear; clc; close all;

%% Constants and unit conversions
in2m = 0.0254;          % inches -> meters
g    = 9.81;            % gravity [m/s^2]

%% Example 1: Steel ruler (Week 6 system check)
% Given: steel ruler, 25 mm wide, 0.8 mm thick, 250 mm past the clamp,
% 10 g weight at the tip.
% Find:  I, EI, mass per length, tip deflection, first bending frequency.
% Replace b, h, L with your own ruler's measured dimensions.

fprintf('===== Example 1: Steel ruler =====\n');
E   = 200e9;            % Young's modulus, steel [Pa]
rho = 7850;             % density, steel [kg/m^3]
b   = 0.025;            % width [m]
h   = 0.0008;           % thickness [m]
L   = 0.250;            % free length past clamp [m]
P   = 0.010 * g;        % tip load from 10 g weight [N]

ex1 = cantilever_calcs(E, rho, b, h, L, P);

% Check against the study guide answers
% Expected: delta ~ 2.4 mm, f1 ~ 10.4 Hz
fprintf('Check: expected delta ~2.4 mm, f1 ~10.4 Hz\n\n');

%% Example 2: Aluminum test fin, treated as a uniform beam
% Given: 6061-T6, thickness 1/16 in, span 4.5 in.
% Find:  first bending frequency f1. Then see how f1 changes if the
%        span is 20% longer.
% TODO: fill in the inputs and call cantilever_calcs.
%       Width b doesn't affect f1 here (why?), so use any reasonable value.

fprintf('===== Example 2: Aluminum fin as a beam =====\n');
E   = 68.9 * 10^9;
rho = 2700 ;
b   = 4 *in2m ;
h   = 1.59 * 10^(-3); % (thickness)
L   = 0.114;
P   = 5;   % any load; frequency doesn't depend on it

% Expected: f1 ~ 99 Hz; with L*1.2, f1 ~ 69 Hz
ex2 = cantilever_calcs(E, rho, b, h, L, P);
fprintf('f1 = %.1f Hz\n\n', ex2.f1);
fprintf('f1 expected = %s \n', '99Hz');

%span 20% longer
L = 1.2 * L;
ex2_0 = cantilever_calcs(E, rho, b, h, L, P);
fprintf('With 20%% longer span, f1 = %.1f Hz\n\n', ex2_0.f1);
fprintf('f1 expected = %s \n', '69Hz');

%% Example 3: Bending stress and deflection under a 5 N push
% Given: same fin, width b = 4 in (average chord), 5 N at the tip.
% Find:  root moment, max root stress, tip deflection, % of yield.
% TODO: fill in and compare stress to 6061-T6 yield (~276 MPa).

fprintf('===== Example 3: Fin under a 5 N push =====\n');
sigma_yield = 276e6;   % [Pa]
E   = 68.9 * 10^9;
rho = 2700 ;
b   = 4 *in2m ;
h   = 1.59 * 10^(-3); % (thickness)
L   = 0.114;
P   = 5; 
ex3 = cantilever_calcs(E, rho, b, h, L, P);

fprintf('Root Moment: %.3f N*m \n', ex3.M_root);
fprintf('Max Root Stress: %.3f MPa \n', ex3.sigma_max/(10^6));
fprintf('Tip Deflection: %.3f mm \n', ex3.delta * 1000);
fprintf('Root stress is %.1f%% of yield\n', 100*ex3.sigma_max/sigma_yield);

fprintf('Expected: sigma ~ 13 MPa, delta ~ 1.1 mm\n');

%% Example 4: Shear modulus from E and Poisson's ratio
% TODO: compute G = E / (2(1+nu)) for 6061-T6 (nu = 0.33).
% Expected: G ~ 26 GPa

G = E / (2 * (1 + 0.33) );
fprintf('Shear Modulus: %.3f GPa\n', G/10^9);
