# Thermodynamics II: MATLAB and EES Projects

The six computational project series I completed in Thermodynamics II at Sharif University of Technology between April and July 2026, submitted as eight packages. They cover three short EES exercises, an ideal reheat Rankine cycle, an air-standard dual cycle with polytropic processes, a transient model of a reciprocating air compressor with spring-loaded valves, an R134a vapor-compression cycle solved in MATLAB with REFPROP and in EES, and an evaporator and equilibrium reformer for methanol steam reforming.

For the report I rechecked every model independently in Python, with CoolProp properties and line-by-line ports of the compressor and reformer models. The checks confirmed most results to the printed digits and also found three faults in the saved work, listed below.

| Series | Files dated | Tool | Topic | Folder |
|:--|:--|:--|:--|:--|
| 1 | 20 Apr 2026 | EES | Heat-pump payback, available work of a cooling body, polytropic compression of nitrogen | [`series-1-ees-exercises`](series-1-ees-exercises) |
| 2 | 27 Apr to 3 May 2026 | EES | Ideal reheat Rankine cycle and a reheat-pressure study | [`series-2-reheat-rankine`](series-2-reheat-rankine) |
| 3 | 10 May 2026 | EES | Air-standard dual cycle with polytropic compression and expansion | [`series-3-dual-cycle`](series-3-dual-cycle) |
| 4 | 6 Jun 2026 | EES | Transient reciprocating air compressor with valve dynamics, integrated by fourth-order Runge-Kutta | [`series-4-reciprocating-compressor`](series-4-reciprocating-compressor) |
| 5-1 | 15 Jun 2026 | MATLAB, REFPROP | R134a vapor-compression cycle and temperature sweeps | [`series-5-refrigeration/matlab`](series-5-refrigeration/matlab) |
| 5-2 | 15 Jun 2026 | EES | Ideal R134a cycle and an evaporator-pressure sweep | [`series-5-refrigeration/ees`](series-5-refrigeration/ees) |
| 6-1 | 5 Jul 2026 | MATLAB | Methanol evaporator and steam-reformer equilibrium | [`series-6-methanol-reformer/matlab`](series-6-methanol-reformer/matlab) |
| 6-2 | 5 Jul 2026 | EES | The same model in two EES codes | [`series-6-methanol-reformer/ees`](series-6-methanol-reformer/ees) |

Every `.EES` file has a plain-text copy of its Equations window next to it (`.equations.txt`), so the models can be read on GitHub without EES.

## Highlights

**Reheat Rankine cycle (series 2).** Steam enters both turbines at 500 °C with the boiler at 15 MPa and the condenser at 10 kPa. Over the ten reheat pressures of the EES table, the thermal efficiency peaks near 4.2 MPa at 42.87%, and CoolProp reproduces every point within 0.0001 percentage point.

![Thermal efficiency of the ideal reheat cycle against reheat pressure, EES points and CoolProp curve](docs/images/reheat-efficiency-vs-pressure.png)

**Reciprocating compressor (series 4).** The EES model follows the cylinder pressure and the lift of the spring-loaded suction and discharge valves through each revolution. A Python port reproduces the saved pressure history within 0.08%. In the third cycle at 1200 rpm the compressor takes 1.50 kW, with a volumetric efficiency of 82.1% and an isentropic efficiency of 86.0%.

![Indicator diagram of the first and third cycles and the lift of the suction and discharge valves, from the saved EES integral table](docs/images/compressor-indicator-diagram.png)

**R134a refrigeration (series 5).** For 5 kW of cooling the base cycle has a COP of 3.22 and needs 1.55 kW of compressor power. CoolProp reproduces the MATLAB states and sweeps, which used REFPROP, to the printed digits, and the EES version of the ideal cycle within 0.04% in COP.

![The base R134a cycle on T-s and P-h diagrams, redrawn from the MATLAB state points](docs/images/r134a-cycle-ts-ph.png)

**Methanol reformer (series 6).** Both codes compute the evaporator duty and the equilibrium of methanol steam reforming with the water-gas shift over 150 to 350 °C. The two EES codes agree with the converged solution to six digits. The MATLAB curves drift below equilibrium from 190 °C and fall in steps at higher temperature; the port showed that the steps come from clipping the reaction extents in the solver, not from the chemistry.

![Hydrogen yield, CO mole fraction and reformer heat load against temperature: saved MATLAB result and converged solution](docs/images/reformer-results.png)

## Independent checks

| Series | Check | Outcome |
|:--|:--|:--|
| 1 | Recalculation, CoolProp for nitrogen | Payback exact; the available work was not saved and was recomputed; one heat value is shifted by temperature calls in °C |
| 2 | CoolProp on all ten points | Within 0.0001 point; optimum near 4.2 MPa |
| 3 | CoolProp, ideal-gas air | The saved values need a 273.15 K shift; 57.0% at a compression ratio of 14 |
| 4 | Saved table, Python port | 1.504 kW, 82.1%, 86.0%; polytropic exponent 1.35, not 1.465 |
| 5-1 | CoolProp states and sweeps | Agreement to the printed digits; COP 3.22 |
| 5-2 | CoolProp, ideal cycle | COP within 0.04% |
| 6-1 | Python port, converged solution | Off equilibrium from 190 °C; the plateau is produced by clipping |
| 6-2 | Converged solution against EES | Agreement to six digits |

## Running the models

- **EES files** need [EES](https://fchartsoftware.com/ees/) (Engineering Equation Solver). Open a file and press Solve (F2); the parametric and integral tables reproduce the plots in the report.
- **Series 5-1** needs MATLAB and NIST REFPROP, which is licensed separately and not included: `r134a_cycle_refprop.m` calls REFPROP's `refpropm` function, which must be on the MATLAB path.
- **Series 6-1** needs MATLAB with the Optimization Toolbox for `fsolve`.

The figures each MATLAB script produced are saved next to it.

The original Persian write-ups and the handwritten pages of series 1 are not part of this repository; the English report covers all eight submissions.

## Report

[docs/Thermodynamics Portfolio - Project Report.pdf](docs/Thermodynamics%20Portfolio%20-%20Project%20Report.pdf) ([Word version](docs/Thermodynamics%20Portfolio%20-%20Project%20Report.docx)) documents each series, the independent checks and the limitations.

Course projects for Thermodynamics II (instructor: Dr. Hossein Pakzad), Sharif University of Technology.

## License

MIT License. See [LICENSE](LICENSE).

---

Reza Barzegar, B.Sc. student in Mechanical Engineering, Sharif University of Technology · [github.com/iamrezabarzegar](https://github.com/iamrezabarzegar)
