%% Spring-Mass-Damper: Simulated Fin Tap
% Rocket Fin Modal Study - Phase 1, Topic 3 (vibrations basics)
% Author: Casey Ayres
% Date:   Nov 11 2026
% Units: SI (m, N, kg, s, Hz)
%
% Purpose: Model the fin as a spring-mass-damper, "tap" it with an
% initial velocity, and plot the ringing decay.

clear; clc; close all;

%% Inputs
% k    = fin stiffness from Week 3 Example 3 [N/m]
% m    = fin effective mass [kg]
% zeta = damping ratio (start with 0.01)
% v0   = tap modeled as an initial velocity of 0.1 m/s

k = 4690;
m = 0.0117;
zeta = 0.01;
v0 = 0.1;

m_sensor = m +0.002;


%% Derived values
% omega_n, f_n, and damping coefficient c from zeta = c/(2*sqrt(k*m))

omega_n = sqrt(k/m);
c = zeta * (2 * sqrt(k*m));

omega_n_sensor = sqrt(k/m_sensor);
c_sensor = zeta * (2 * sqrt(k*m_sensor));


%% Equation of motion in state-space form
% States: x(1) = position, x(2) = velocity
% Write an anonymous function f = @(t, x) [ ... ; ... ];
% x1_dot = x2;
% x2_dot = -(c/m)*x2 - (k/m)*x1;

f = @(t, x) [ x(2) ;  -(c/m)*x(2) - (k/m)*x(1)];

f_sensor = @(t, x) [ x(2) ;  -(c_sensor/m_sensor)*x(2) - (k/m_sensor)*x(1)];





%% Solve with ode45
% tspan = evenly spaced times from 0 to 0.5 s (e.g. step 1e-4)
% x0    = [initial position; initial velocity]
% [t, X] = ode45(f, tspan, x0);


tspan = 0:1e-4:0.5;
x0 = [0; 0.1];          % start at rest position, tap = 0.1 m/s
[t, X] = ode45(f, tspan, x0);

[tSensor, XSensor] = ode45(f_sensor, tspan, x0);





%% Plot response and decay envelope
% Plot position vs time
% Overlay +/- X0*exp(-zeta*omega_n*t), with X0 ~ v0/omega_n
% Label axes with units, add a legend

x = X(:,1);
X0 = v0/omega_n;
envelope = X0*exp(-zeta*omega_n*t);

x_sensor = XSensor(:,1);
X0_sensor = v0/omega_n_sensor;
envelope_sensor = X0_sensor*exp(-zeta*omega_n_sensor*t);

subplot(2,1,1);
hold on;
plot(t, x.*1000);               
plot(t, envelope .* 1000, 'r--');
plot(t, -envelope .* 1000, 'r--');
hold off;
xlabel('Time [s]'); ylabel('Position [mm]');
title('Simulated fin tap response');
legend('Response', 'Decay envelope');
grid on;

subplot(2,1,2);
hold on;
plot(t, x_sensor.*1000);               
plot(t, envelope_sensor .* 1000, 'r--');
plot(t, -envelope_sensor .* 1000, 'r--');
hold off;
xlabel('Time [s]'); ylabel('Position [mm]');
title('Simulated fin tap response with sensor mass');
legend('Response', 'Decay envelope');
grid on;

%% Check: measured frequency
% Find the peaks (findpeaks, or by hand from the plot)
% Average time between peaks -> period -> frequency
% Compare to f_n
% Inital: (0.0025, 0.155465) (0.0124, 0.146019)
% with sensor mass(0.0027, 0.168234) (0.0134,0.158024)
T = 0.0124-0.0025;
f_graph = 1 / T;
fn = omega_n / (2*pi);

T_sensor = 0.0134-0.0027;
f_graph_sensor = 1 / T_sensor;
fn_sensor = omega_n_sensor / (2*pi);

fprintf('Frequency from graph: %.3f cycles/sec\n',f_graph);
fprintf('Natural frequency: %.3f cycles/sec\n',fn);

fprintf('Frequency with sensor from graph: %.3f cycles/sec\n',f_graph_sensor);
fprintf('Natural frequency with sensor: %.3f cycles/sec\n',fn_sensor);




%% Check: recover damping ratio
% Use two peaks one cycle apart -> log decrement -> zeta
% Compare to the zeta you put in

zeta_graph = log(0.155465/0.146019)/(2*pi);

fprintf('Zeta from graph: %.3f \n',zeta_graph);
fprintf('Predicted zeta: %.3f \n',zeta);




%% Experiment 1: add 2 g sensor mass
% Rerun with m + 0.002 kg and compare frequencies

fprintf('\nExperiment 1: add 2 g sensor mass\n');
fprintf('Frequency from graph: %.3f cycles/sec\n',f_graph);
fprintf('Frequency with sensor from graph: %.3f cycles/sec\n',f_graph_sensor);
%% Experiment 2: change damping
% Try zeta = 0.001, 0.05, 0.5 and compare plots (subplot or a loop)
fprintf('\nExperiment 2: change damping\n');

zetas = [0.001, 0.01,0.05, 0.5];
figure;

for i = 1:length(zetas)
    subplot(2,2,i);

    c = zetas(i) * (2 * sqrt(k*m));
    envelope = X0*exp(-zetas(i)*omega_n*t);
    f = @(t, x) [ x(2) ;  -(c/m)*x(2) - (k/m)*x(1)];
    [t, X] = ode45(f, tspan, x0);
    x = X(:,1);
   
    hold on;
    plot(t, x.*1000);               
    plot(t, envelope .* 1000, 'r--');
    plot(t, -envelope .* 1000, 'r--');
    hold off;
    xlabel('Time [s]'); ylabel('Position [mm]');
    title(['Fin tap response ' num2str(zetas(i)) ' zeta']);
    legend('Response', 'Decay envelope');
    grid on;

end


