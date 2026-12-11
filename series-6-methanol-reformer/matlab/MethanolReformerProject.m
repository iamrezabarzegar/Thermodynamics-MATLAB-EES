clear; clc; close all;

Kv = 1e-5;
P_set = 101325;
T_tank_C = 100;           
T_tank_K = T_tank_C + 273.15;
P_ref = 101325;           

x_H2O = 0.85; 
x_MeOH = 0.15;

Ant_MeOH = [7.89750, 1474.08, 229.13];
Ant_H2O  = [8.07131, 1730.63, 233.426];

P_sat_MeOH = (10^(Ant_MeOH(1) - Ant_MeOH(2)/(T_tank_C + Ant_MeOH(3)))) * 133.322;
P_sat_H2O  = (10^(Ant_H2O(1) - Ant_H2O(2)/(T_tank_C + Ant_H2O(3)))) * 133.322;

P_total = x_MeOH * P_sat_MeOH + x_H2O * P_sat_H2O;

y_MeOH = (x_MeOH * P_sat_MeOH) / P_total;
y_H2O  = (x_H2O * P_sat_H2O) / P_total;

if P_total > P_set
    n_dot_out = Kv * (P_total - P_set); % [mol/s]
else
    n_dot_out = 0;
    error('Tank pressure is lower than P_set. Increase Tank Temperature.');
end

fprintf('--- Evaporator Results ---\n');
fprintf('Tank Pressure: %.2f Pa\n', P_total);
fprintf('Total Molar Flow to Reformer: %.4f mol/s\n', n_dot_out);
fprintf('Vapor Composition -> MeOH: %.3f, H2O: %.3f\n\n', y_MeOH, y_H2O);

T_ref_C = 150:5:350;     
T_ref_K = T_ref_C + 273.15; 
N_points = length(T_ref_K);

z_MeOH = zeros(1, N_points); z_H2O = zeros(1, N_points);
z_CO2  = zeros(1, N_points); z_H2  = zeros(1, N_points); z_CO = zeros(1, N_points);
H2_yield = zeros(1, N_points);
Q_ref_kW = zeros(1, N_points);

n0_MeOH = y_MeOH;
n0_H2O  = y_H2O;

dH_SR = 49500;   
dH_RWGS = 41200; 

Cp_MeOH = 50; Cp_H2O = 35;

options = optimoptions('fsolve', 'Display', 'none', ...
    'FunctionTolerance', 1e-12, 'StepTolerance', 1e-12);

guess = [0.999 * n0_MeOH, 0.01 * n0_MeOH]; 

for i = 1:N_points
    T = T_ref_K(i);
    
    K1 = exp(-58200/(8.314*T) + 70.5); 
    K2 = exp(-41200/(8.314*T) + 42.5/8.314);
    
    obj_fun = @(xi) eq_system(xi, n0_MeOH, n0_H2O, K1, K2, P_ref);
    
    [xi_sol, ~, exitflag] = fsolve(obj_fun, guess, options);
    
    if exitflag <= 0
        fprintf('Warning: fsolve did not converge at T = %d C\n', T_ref_C(i));
    end
    
    guess = xi_sol; 
    
    xi_1 = xi_sol(1); xi_2 = xi_sol(2);
    
    xi_1 = max(0, min(xi_1, n0_MeOH));
    xi_2 = max(0, min(xi_2, xi_1));
    
    n_MeOH = n0_MeOH - xi_1;
    n_H2O  = n0_H2O - xi_1 + xi_2;
    n_CO2  = xi_1 - xi_2;
    n_H2   = 3*xi_1 - xi_2;
    n_CO   = xi_2;
    n_tot  = n_MeOH + n_H2O + n_CO2 + n_H2 + n_CO;
    
    z_MeOH(i) = n_MeOH / n_tot;
    z_H2O(i)  = n_H2O / n_tot;
    z_CO2(i)  = n_CO2 / n_tot;
    z_H2(i)   = n_H2 / n_tot;
    z_CO(i)   = n_CO / n_tot;
    
    H2_yield(i) = n_H2 / n0_MeOH;
    
    Q_preheat = n_dot_out * (y_MeOH*Cp_MeOH + y_H2O*Cp_H2O) * (T - T_tank_K);
    Q_rxn = n_dot_out * (xi_1 * dH_SR + xi_2 * dH_RWGS);
    Q_ref_kW(i) = (Q_preheat + Q_rxn) / 1000; 
end

figure('Name', 'Product Composition', 'Position', [100, 100, 800, 500]);
plot(T_ref_C, z_H2, 'b-', 'LineWidth', 2); hold on;
plot(T_ref_C, z_CO2, 'g--', 'LineWidth', 2);
plot(T_ref_C, z_H2O, 'c-.', 'LineWidth', 2);
plot(T_ref_C, z_MeOH, 'm:', 'LineWidth', 2);
xlabel('Reformer Temperature [^\circC]', 'FontSize', 12);
ylabel('Mole Fraction [-]', 'FontSize', 12);
title('Equilibrium Composition vs. Temperature', 'FontSize', 14);
legend('H_2', 'CO_2', 'H_2O', 'CH_3OH', 'Location', 'best');
grid on;

figure('Name', 'H2 Yield');
plot(T_ref_C, H2_yield, 'b-', 'LineWidth', 2);
xlabel('Reformer Temperature [^\circC]', 'FontSize', 12);
ylabel('H_2 Yield (mol H_2 / mol MeOH_{feed})', 'FontSize', 12);
title('Hydrogen Yield vs. Temperature', 'FontSize', 14);
grid on;

figure('Name', 'CO Concentration');
plot(T_ref_C, z_CO * 1e6, 'r-', 'LineWidth', 2);
xlabel('Reformer Temperature [^\circC]', 'FontSize', 12);
ylabel('CO Mole Fraction [ppm]', 'FontSize', 12);
title('Carbon Monoxide Concentration vs. Temperature', 'FontSize', 14);
grid on;

figure('Name', 'Heat Load');
plot(T_ref_C, Q_ref_kW, 'k-', 'LineWidth', 2);
xlabel('Reformer Temperature [^\circC]', 'FontSize', 12);
ylabel('Reformer Heat Load (Q) [kW]', 'FontSize', 12);
title('Thermal Energy Required vs. Temperature', 'FontSize', 14);
grid on;

function F = eq_system(x, n0_MeOH, n0_H2O, K1, K2, P_ref)
    xi1 = x(1); xi2 = x(2);
    
    n_MeOH = max(1e-12, n0_MeOH - xi1);
    n_H2O  = max(1e-12, n0_H2O - xi1 + xi2);
    n_CO2  = max(1e-12, xi1 - xi2);
    n_H2   = max(1e-12, 3*xi1 - xi2);
    n_CO   = max(1e-12, xi2);
    n_tot  = n_MeOH + n_H2O + n_CO2 + n_H2 + n_CO;
    
    P_MeOH = (n_MeOH / n_tot) * (P_ref / 101325);
    P_H2O  = (n_H2O / n_tot)  * (P_ref / 101325);
    P_CO2  = (n_CO2 / n_tot)  * (P_ref / 101325);
    P_H2   = (n_H2 / n_tot)   * (P_ref / 101325);
    P_CO   = (n_CO / n_tot)   * (P_ref / 101325);
    
    F(1) = (P_CO2 * (P_H2^3)) / K1 - P_MeOH * P_H2O;
    F(2) = P_CO * P_H2O - K2 * P_CO2 * P_H2;
end