# Modeling and Nonlinear Control of a Continuous Photobioreactor

**BIOPROCESSES · NONLINEAR CONTROL**  
[Research portfolio](https://github.com/AmirHajibeygi) · [All projects](https://github.com/AmirHajibeygi?tab=repositories)

---

<div align="center">

<img src="SIM/S1/Result/1.jpg" alt="Illustrative simulation figure from the photobioreactor study." width="680">

<sub>Illustrative simulation figure from the photobioreactor study.</sub>

</div>

## Project at a glance

| | |
| --- | --- |
| **Problem** | How can biomass production be controlled in a coupled nonlinear photobioreactor? |
| **Method** | Model the process in MATLAB/Simulink and investigate PI, nonlinear control, feedforward and state estimation. |
| **Result and scope** | The project reports scenario-dependent simulated responses; comparisons depend on the chosen model, tuning and disturbances. |

**Contents:** [Project objective](#project-objective) · [Process and variables](#process-and-variables) · [Open-loop behavior and sensitivity](#open-loop-behavior-and-sensitivity) · [Controllers investigated](#controllers-investigated) · [Observer-based control](#observer-based-control) · [What the simulations show](#what-the-simulations-show) · [Repository map](#repository-map) · [Running and interpreting the files](#running-and-interpreting-the-files)

**Related projects:** [bioethanol bioreactor control](https://github.com/AmirHajibeygi/Bioethanol-Bioreactor-Modern-Control)

---

## Project objective

This project models a continuous microalgae photobioreactor and compares ways of controlling its biomass output. The central engineering problem is that biomass growth, substrate consumption, and intracellular storage are coupled and nonlinear. Changes in feed or environmental conditions affect several states, while some intracellular quantities are difficult to measure online.

The report develops a model from a published process reference, implements it in MATLAB/Simulink, and investigates open-loop behavior, feedback control, feedforward compensation, and state estimation. The repository provides the simulation models, MATLAB scripts, and result figures for these studies.

## Process and variables

A continuous feed supplies substrates to the reactor while liquid leaves the reactor. Microalgae grow and consume carbon and nitrogen; the model also tracks intracellular nitrogen and lipids. The reported state variables are:

| Symbol | Physical meaning |
| --- | --- |
| `x` | Functional biomass concentration. |
| `S1` | Carbon-substrate concentration. |
| `S2` | Nitrogen-substrate concentration. |
| `Q` | Intracellular nitrogen content. |
| `L` | Intracellular lipid content. |
| `X` | Total biomass output used in the control studies. |

The model is nonlinear because the biological rates depend on the states and operating conditions. The project examines feed flow `Fin`, incident light `I0`, and inlet carbon and nitrogen substrate concentrations. The exact kinetic equations, parameters, and units belong to the supplied Simulink models; a generic description here is not a substitute for inspecting those models.

## Open-loop behavior and sensitivity

The open-loop study starts from a nominal operating point and observes the evolution of the biomass and substrate states. A sensitivity study then applies positive and negative changes to individual inputs and compares the resulting trajectories. The report identifies feed flow as the manipulated variable for biomass control and inlet carbon-substrate concentration as a particularly influential disturbance for the tested conditions.

![Open-loop photobioreactor response](SIM/S1/Result/1.jpg)

*The supplied open-loop plot shows the time evolution of the modeled process. The other state responses and test conditions should be read with the associated model and script.*

![Example input sensitivity](SIM/S2/Result/1.jpg)

*An example of the input-sensitivity study. Sensitivity is operating-point dependent: it should not be interpreted as a universal ranking for every reactor condition.*

## Controllers investigated

### PI baseline

The project first uses a proportional–integral controller as a conventional benchmark. The controller acts on biomass tracking error and adjusts inlet flow. The report discusses slow response, restricted tracking range, and actuator saturation under some large negative disturbances. The available response plots and model correspond to the particular gains and scenarios implemented in `SIM/S3/`.

### Input–output feedback linearization (GLC)

A model-based control law uses the nonlinear process model to transform the relationship between the manipulated input and biomass output into an approximately linear input–output relationship. An outer controller then determines the desired response. The report considers disturbance rejection and both step and sinusoidal setpoint tracking.

This approach can improve response in the tested scenarios, but cancellation depends on model accuracy and on the control law remaining well-defined in the operating region. The report discusses zero dynamics; its informal appendix arguments should not be taken as an independently verified general stability certificate.

### Integral sliding-mode control (ISMC)

The ISMC case combines a model-based component with a switching/robust component based on an integral sliding variable. It is investigated for setpoint tracking, disturbances, and parameter uncertainty. The report presents improved robustness for its selected cases relative to the model-dependent baseline. Control signal behavior and actuator limitations still matter when interpreting the result.

### Feedforward plus feedback

The report also investigates a feedforward–feedback structure in which a measured disturbance is used alongside the feedback linearization law. Its purpose is to respond to changes in inlet substrate conditions using the disturbance measurement, instead of waiting only for the resulting biomass error. Its performance depends on disturbance measurement, model accuracy, and the scenarios used.

## Observer-based control

The controllers above can depend on internal states that are not all readily available from online measurements. The project therefore studies observability and combines ISMC with a reduced-order sliding-mode observer. The report examines measured biomass and substrate information and uses the observer to estimate internal quantities for the simulated control loop.

![Observer-based control example](SIM/S7/Result/1.jpg)

*An example from the supplied ISMC/observer study. Other figures in `SIM/S7/Result/` show additional state and estimation responses. The report describes good agreement for the displayed cases; it does not establish accuracy for all disturbances or operating conditions.*

## What the simulations show

Across the tested cases, the report uses the PI controller as a baseline, then investigates whether nonlinear compensation, sliding-mode action, measured-disturbance feedforward, and state estimation improve control. The comparisons are conditional on the selected model, nominal point, tuning, disturbances, and input constraints. They should not be generalized into a ranking for all photobioreactors without additional experiments.

## Repository map

| Directory | Study and supplied files |
| --- | --- |
| `SIM/S1/` | Open-loop Simulink model and response script. |
| `SIM/S2/` | Open-loop sensitivity analysis. |
| `SIM/S3/` | PI baseline and response plots. |
| `SIM/S4/` | Input–output feedback linearization for regulation and tracking. |
| `SIM/S5/` | ISMC regulation, tracking, and uncertainty cases. |
| `SIM/S6/` | Feedforward–feedback cases. |
| `SIM/S7/` | ISMC combined with a sliding-mode observer. |
| `Reference/` | Supplied course/reference materials. |
| `Present/` | Supplied project presentation. |

## Running and interpreting the files

The Simulink files identify MATLAB **R2021b** in their metadata. Open the relevant study folder, inspect the `.slx` model and accompanying `.m` script, and confirm the workspace variables, initial conditions, and toolbox availability before running. For example, the sensitivity script loads `OpenLoop_Sen.slx`. Some plotting scripts expect simulation output in the workspace; `SIM/S1/Sys_Response.m` expects `out` and has example simulation lines commented out.

These files are retained as supplied. The models and reported results have not been independently executed during this documentation update; verify the assumptions and numerical behavior before using them in further work.

**Contributors:** Mobin Vandalvand and Amir Hajibeygi, Sharif University of Technology. Course instructor: Ramin Bozorgmehry.
