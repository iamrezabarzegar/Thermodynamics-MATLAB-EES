% =========================================================================
% Project: Vapor Compression Refrigeration Cycle with REFPROP
% Refrigerant: R134a
% =========================================================================
clear; clc; close all;

%% --- Initial Parameters ---
fluid = 'R134a';
T_evap_C = -10;     % Evaporator Temperature [°C]
T_cond_C = 40;      % Condenser Temperature [°C]
Q_dot_evap = 5;     % Cooling Capacity [kW]
eta_comp = 0.8;     % Compressor Isentropic Efficiency

fprintf('========================================================\n');
fprintf('Part 1: Base Cycle Calculation\n');
fprintf('========================================================\n');

% Call the cycle solver function
cycle = solve_refrigeration_cycle(T_evap_C, T_cond_C, Q_dot_evap, eta_comp, fluid);

% Display Point Properties
fprintf('Point\t T [°C]\t\t P [kPa]\t h [kJ/kg]\t s [kJ/kg.K]\n');
fprintf('--------------------------------------------------------\n');
for i = 1:4
    fprintf('%d\t\t %7.2f\t %7.2f\t %7.2f\t %7.4f\n', ...
        i, cycle.T(i), cycle.P(i), cycle.h(i), cycle.s(i));
end

% Display System Performance
fprintf('--------------------------------------------------------\n');
fprintf('Mass Flow Rate (m_dot): \t %.4f kg/s\n', cycle.m_dot);
fprintf('Compressor Work (W_comp): \t %.2f kW\n', cycle.W_dot_comp);
fprintf('Condenser Heat (Q_cond): \t %.2f kW\n', cycle.Q_dot_cond);
fprintf('Coefficient of Performance: \t %.2f\n', cycle.COP);

%% --- Part 2: Plotting T-s and P-h Diagrams ---
fprintf('\nGenerating T-s and P-h diagrams (Part 2)...\n');
plot_cycle_diagrams(cycle, fluid);

%% --- Part 3: Parametric Analysis ---
fprintf('Running Parametric Analysis (Part 3)...\n');

% 3.1: Effect of Evaporator Temperature [-20 to 5 °C] (T_cond = constant)
T_evap_range = -20:1:5;
COP_evap = zeros(size(T_evap_range));
W_comp_evap = zeros(size(T_evap_range));

for i = 1:length(T_evap_range)
    res = solve_refrigeration_cycle(T_evap_range(i), T_cond_C, Q_dot_evap, eta_comp, fluid);
    COP_evap(i) = res.COP;
    W_comp_evap(i) = res.W_dot_comp;
end

figure('Name', 'Parametric: Effect of T_evap', 'Position', [100, 100, 800, 400]);
subplot(1,2,1);
plot(T_evap_range, COP_evap, 'b-', 'LineWidth', 2);
xlabel('Evaporator Temperature [^\circC]'); ylabel('COP');
title('Effect of T_{evap} on COP'); grid on;

subplot(1,2,2);
plot(T_evap_range, W_comp_evap, 'r-', 'LineWidth', 2);
xlabel('Evaporator Temperature [^\circC]'); ylabel('Compressor Work [kW]');
title('Effect of T_{evap} on W_{comp}'); grid on;

% 3.2: Effect of Condenser Temperature [30 to 50 °C] (T_evap = constant)
T_cond_range = 30:1:50;
COP_cond = zeros(size(T_cond_range));
W_comp_cond = zeros(size(T_cond_range));

for i = 1:length(T_cond_range)
    res = solve_refrigeration_cycle(T_evap_C, T_cond_range(i), Q_dot_evap, eta_comp, fluid);
    COP_cond(i) = res.COP;
    W_comp_cond(i) = res.W_dot_comp;
end

figure('Name', 'Parametric: Effect of T_cond', 'Position', [150, 150, 800, 400]);
subplot(1,2,1);
plot(T_cond_range, COP_cond, 'b-', 'LineWidth', 2);
xlabel('Condenser Temperature [^\circC]'); ylabel('COP');
title('Effect of T_{cond} on COP'); grid on;

subplot(1,2,2);
plot(T_cond_range, W_comp_cond, 'r-', 'LineWidth', 2);
xlabel('Condenser Temperature [^\circC]'); ylabel('Compressor Work [kW]');
title('Effect of T_{cond} on W_{comp}'); grid on;

fprintf('Done.\n');

% =========================================================================
% LOCAL FUNCTIONS
% =========================================================================

function res = solve_refrigeration_cycle(T_evap_C, T_cond_C, Q_dot_evap, eta_comp, fluid)
    % Converts Celsius to Kelvin for REFPROP
    T_evap_K = T_evap_C + 273.15;
    T_cond_K = T_cond_C + 273.15;
    
    % Initialize arrays
    T = zeros(1,4); P = zeros(1,4); h = zeros(1,4); s = zeros(1,4);
    
    % --- State 1: Compressor Inlet (Saturated Vapor) ---
    T(1) = T_evap_C;
    P(1) = refpropm('P', 'T', T_evap_K, 'Q', 1, fluid);
    h(1) = refpropm('H', 'T', T_evap_K, 'Q', 1, fluid) / 1000; % Convert J/kg to kJ/kg
    s(1) = refpropm('S', 'T', T_evap_K, 'Q', 1, fluid) / 1000; % Convert J/kg.K to kJ/kg.K
    
    % --- State 2s & 2: Compressor Exit ---
    P(2) = refpropm('P', 'T', T_cond_K, 'Q', 0, fluid);
    h2s = refpropm('H', 'P', P(2), 'S', s(1)*1000, fluid) / 1000;
    
    % Actual Enthalpy using isentropic efficiency
    h(2) = h(1) + (h2s - h(1)) / eta_comp;
    T(2) = refpropm('T', 'P', P(2), 'H', h(2)*1000, fluid) - 273.15;
    s(2) = refpropm('S', 'P', P(2), 'H', h(2)*1000, fluid) / 1000;
    
    % --- State 3: Condenser Exit (Saturated Liquid) ---
    T(3) = T_cond_C;
    P(3) = P(2);
    h(3) = refpropm('H', 'T', T_cond_K, 'Q', 0, fluid) / 1000;
    s(3) = refpropm('S', 'T', T_cond_K, 'Q', 0, fluid) / 1000;
    
    % --- State 4: Expansion Valve Exit ---
    h(4) = h(3);
    P(4) = P(1);
    T(4) = refpropm('T', 'P', P(4), 'H', h(4)*1000, fluid) - 273.15;
    s(4) = refpropm('S', 'P', P(4), 'H', h(4)*1000, fluid) / 1000;
    
    % --- Performance Calculations ---
    m_dot = Q_dot_evap / (h(1) - h(4)); % [kg/s]
    W_dot_comp = m_dot * (h(2) - h(1)); % [kW]
    Q_dot_cond = m_dot * (h(2) - h(3)); % [kW]
    COP = Q_dot_evap / W_dot_comp;
    
    % --- Store Results ---
    res.T = T; res.P = P; res.h = h; res.s = s;
    res.m_dot = m_dot;
    res.W_dot_comp = W_dot_comp;
    res.Q_dot_cond = Q_dot_cond;
    res.COP = COP;
end

function plot_cycle_diagrams(cycle, fluid)
    % Extract Saturation Dome
    T_trip = refpropm('T', 'R', 0, ' ', 0, fluid);
    T_crit = refpropm('T', 'C', 0, ' ', 0, fluid);
    
    T_sat = linspace(T_trip + 1, T_crit - 0.1, 100);
    s_liq = zeros(size(T_sat)); s_vap = zeros(size(T_sat));
    h_liq = zeros(size(T_sat)); h_vap = zeros(size(T_sat));
    P_sat = zeros(size(T_sat));
    
    for i = 1:length(T_sat)
        P_sat(i) = refpropm('P', 'T', T_sat(i), 'Q', 0, fluid);
        s_liq(i) = refpropm('S', 'T', T_sat(i), 'Q', 0, fluid) / 1000;
        s_vap(i) = refpropm('S', 'T', T_sat(i), 'Q', 1, fluid) / 1000;
        h_liq(i) = refpropm('H', 'T', T_sat(i), 'Q', 0, fluid) / 1000;
        h_vap(i) = refpropm('H', 'T', T_sat(i), 'Q', 1, fluid) / 1000;
    end
    
    % Cycle plotting arrays (close the loop 1-2-3-4-1)
    T_cyc = [cycle.T, cycle.T(1)];
    s_cyc = [cycle.s, cycle.s(1)];
    P_cyc = [cycle.P, cycle.P(1)];
    h_cyc = [cycle.h, cycle.h(1)];
    
    figure('Name', 'Thermodynamic Diagrams', 'Position', [200, 200, 1000, 500]);
    
    % --- T-s Diagram ---
    subplot(1,2,1);
    plot(s_liq, T_sat - 273.15, 'k--', 'LineWidth', 1.5); hold on;
    plot(s_vap, T_sat - 273.15, 'k--', 'LineWidth', 1.5);
    plot(s_cyc, T_cyc, 'b-o', 'LineWidth', 2, 'MarkerFaceColor', 'b');
    text(cycle.s(1), cycle.T(1)-5, '1'); text(cycle.s(2), cycle.T(2)+5, '2');
    text(cycle.s(3)-0.05, cycle.T(3)+5, '3'); text(cycle.s(4)-0.05, cycle.T(4)-5, '4');
    xlabel('Entropy, s [kJ/kg.K]'); ylabel('Temperature, T [^\circC]');
    title('T-s Diagram'); grid on;
    
    % --- P-h Diagram ---
    subplot(1,2,2);
    plot(h_liq, P_sat, 'k--', 'LineWidth', 1.5); hold on;
    plot(h_vap, P_sat, 'k--', 'LineWidth', 1.5);
    plot(h_cyc, P_cyc, 'r-o', 'LineWidth', 2, 'MarkerFaceColor', 'r');
    set(gca, 'YScale', 'log'); % P-h diagrams are typically log-scale for Pressure
    text(cycle.h(1)+5, cycle.P(1), '1'); text(cycle.h(2)+5, cycle.P(2), '2');
    text(cycle.h(3)-15, cycle.P(3), '3'); text(cycle.h(4)-15, cycle.P(4), '4');
    xlabel('Enthalpy, h [kJ/kg]'); ylabel('Pressure, P [kPa] (Log Scale)');
    title('P-h Diagram'); grid on;
end