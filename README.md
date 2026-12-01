# controls-project

Final project for CHEG 401, *Chemical Process Dynamics and Control*.

The project models a two-drug infusion system that controls two patient variables, mean arterial pressure (MAP) and cardiac output (CO). The drugs are dopamine and sodium nitroprusside (SNP), and the model is developed from Simulink simulations.

## Repository layout

| Folder | Contents |
|---|---|
| `characterization/` | Fits first-order-plus-time-delay (FOPTD) models to the Simulink step responses. The main analysis notebook is `main.ipynb`. |
| `MIMO/` | Simulink model and MATLAB script for the closed-loop two-input, two-output (MIMO) simulation. |
| `pathsim-fopdt/` | Rebuilds the FOPTD models in pathsim and checks them against the Simulink double-step test. |
| `python-control/` | Discrete linear state-space model of the system and a model predictive controller (MPC) built with do-mpc. |
| `rga/` | Relative gain array (RGA) calculation for choosing input-output pairings. |
| `RESOURCES/` | Original Simulink and Word files from the course materials, including the patient model (`Patient.slxp`) and drug model (`drug.slx`). |

## Characterization (`characterization/`)

The notebook `main.ipynb` fits each input-output pair with the FOPTD model from eq. 13.4 of the textbook:

$$
y(t)=\begin{cases}0, & t<\alpha\\ A\,K\,(1-e^{-(t-\alpha)/\tau}), & t\ge\alpha\end{cases}
$$

- **Setpoint step responses.** Dopamine and SNP each have a step response for MAP and CO, fit with $A = 5$. The fitted parameters are $\alpha$, $K$, and $\tau$. The notebook divides each response by $A$ before fitting, so $K$ is the gain for a unit step.
- **Double-step validation.** Both infusions change from 5 to 10 at $t = 20$. The notebook divides the data by 5 to get the unit-step response, then compares it with the sum of the two fitted unit-step responses.
- **Disturbance step.** A step from 0 to 100 at $t = 5$ is fit with $\alpha$ fixed at 0 and $A = 100$. The notebook also includes the same fit for a step to 20. Each fit reports 95% confidence intervals for $\alpha$, $K$, and $\tau$.

### Outputs

- `fits.pdf` and `fits_setpoint.pdf`: setpoint fits.
- `double_step_response.pdf` and `double_step_response_vertical.pdf`: double-step validation (horizontal and vertically stacked layouts).
- `disturbance_fits.pdf` and `disturbance_summary`: disturbance fits and parameter table.
- `transfer_fxn_table.tex` and `transfer_fxn_table_ci.tex`: LaTeX tables of the fitted parameters, with and without 95% confidence intervals.

## MIMO simulation (`MIMO/`)

- `drug_mimo.slx` is the Simulink model of the two-input, two-output system.
- `run_drug_MIMO.m` runs two setpoint cases (MAP 105 → 95 mmHg with CO held, and CO 215 → 230 mL/min/kg with MAP held). Each case is simulated with two loop tunings, and the script prints the final infusion rates. It exports `fig_loop1_setpoint.pdf` and `fig_loop2_setpoint.pdf`.

To run it, open MATLAB in the `MIMO/` folder with Simulink available and run `run_drug_MIMO`.

## pathsim check (`pathsim-fopdt/`)

`fopdt_pathsim.ipynb` refits the FOPTD models using the same procedure as `main.ipynb`. It builds each channel as a source, a delay, and a first-order transfer function, sums the two drug channels for each output, and compares the result with the Simulink double-step test.

## Model predictive control (`python-control/`)

`main.ipynb` defines the transfer functions for the four input-output pairs. It replaces the time delays with second-order Padé approximations and converts the result to a discrete state-space model with $T_s = 0.1$ s. A do-mpc controller uses this model for prediction and as the simulated plant. The horizon is 60 steps (6 s) and the inputs are bounded to $[-1, 1]$.

## Relative gain array (`rga/`)

`rga_analysis.ipynb` computes the RGA for the steady-state gain matrix $K = \begin{bmatrix} 3 & -6 \\ 5 & 12 \end{bmatrix}$ and checks the pairing with its determinant.

## Requirements

- **MATLAB with Simulink** for `MIMO/`, and to open `RESOURCES/` and the `.slx` files.
- **Python 3** with `numpy`, `pandas`, `matplotlib`, `scipy`, `lmfit`, `openpyxl`, and `jinja2` (needed for `DataFrame.to_latex`) for `characterization/`.
- **Python packages** `control`, `casadi`, `do-mpc` for `python-control/`, `pathsim` for `pathsim-fopdt/`, and `numpy` for `rga/`.

## Getting started

```bash
git clone https://github.com/kylecapybara/controls-project.git
cd controls-project
pip install numpy pandas matplotlib scipy lmfit openpyxl jinja2 control casadi do-mpc pathsim
jupyter lab
```

Run the notebooks from their own folders so that relative paths to the `.xlsx` data files resolve.
