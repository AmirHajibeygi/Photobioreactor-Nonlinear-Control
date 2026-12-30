# Nonlinear Control of a Continuous Photobioreactor

This project investigates the modeling and control of a continuous microalgae photobioreactor using MATLAB and Simulink. The supplied models and scripts cover open-loop behavior, input sensitivity, PI control, input–output feedback linearization, integral sliding-mode control, feedforward compensation, and a sliding-mode observer.

## Project workflow

1. Model the continuous photobioreactor and examine its open-loop response.
2. Assess the sensitivity of the process to changes in feed flow, light intensity, and feed substrate concentrations.
3. Evaluate PI control and nonlinear control strategies for disturbance rejection and setpoint tracking.
4. Investigate feedforward compensation and the combination of integral sliding-mode control with a sliding-mode observer.

The repository contains simulation files and project plots. It is not a validated industrial control implementation; interpretations depend on the models, parameters, and test conditions used.

## Example results

### Open-loop response

![Open-loop photobioreactor response](SIM/S1/Result/1.jpg)

The supplied open-loop example displays model responses for biomass and internal states.

### Input sensitivity

![Open-loop sensitivity analysis](SIM/S2/Result/1.jpg)

The sensitivity script applies positive and negative changes to input variables and plots the corresponding simulated responses. Additional plots are in `SIM/S2/Result/`.

### Observer-based control

![Integral sliding-mode control and sliding-mode observer result](SIM/S7/Result/1.jpg)

The final case investigates the combined controller and observer. Results are simulation outputs for the conditions defined by the corresponding files.

## Repository structure

| Folder | Supplied files and purpose |
| --- | --- |
| `SIM/S1/` | Open-loop Simulink model and response-plotting script. |
| `SIM/S2/` | Open-loop sensitivity model and MATLAB script. |
| `SIM/S3/` | PI control case with Ziegler–Nichols tuning and response script. |
| `SIM/S4/` | Input–output feedback-linearization models for regulation and setpoint tracking. |
| `SIM/S5/` | Integral sliding-mode control models for regulation, setpoint tracking, and an additional case. |
| `SIM/S6/` | Input–output feedback linearization with feedforward models. |
| `SIM/S7/` | Integral sliding-mode control combined with a sliding-mode observer. |

Each `Result/` directory contains the project-supplied plots for that case. Generated Simulink cache and build directories are excluded.

## Running the project

The Simulink files identify MATLAB **R2021b** in their metadata. MATLAB and Simulink are required; additional toolbox requirements have not been independently checked.

Open the relevant `SIM/Sn` folder in MATLAB, inspect the associated `.slx` model and `.m` script, and run the desired case from that folder. For example, the sensitivity script loads `OpenLoop_Sen.slx`. Some scripts depend on workspace variables or simulation output; in particular, `SIM/S1/Sys_Response.m` expects an `out` variable and its example simulation lines are commented out. Review the model configuration and workspace requirements before execution.

The original MATLAB and Simulink files are preserved as supplied. The models were not executed during repository preparation, so working dependencies and numerical results have not been independently verified.

## Project team

Mobin Vandalvand and Amir Hajibeygi, Sharif University of Technology. Course instructor: Ramin Bozorgmehry Boozarjomehry.
