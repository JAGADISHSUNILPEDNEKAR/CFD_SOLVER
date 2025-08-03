# CFD Solver User Guide

## Table of Contents
1. [Introduction](#introduction)
2. [Installation](#installation)
3. [Quick Start](#quick-start)
4. [Configuration](#configuration)
5. [Running Simulations](#running-simulations)
6. [Post-Processing](#post-processing)
7. [Troubleshooting](#troubleshooting)

## Introduction

This CFD solver is designed to solve the incompressible and compressible Navier-Stokes equations with optional turbulence modeling. It supports 2D and 3D simulations with various numerical schemes and boundary conditions.

### Key Features
- Multiple discretization schemes (Upwind, Central, QUICK, TVD)
- SIMPLE, SIMPLEC, and PISO pressure-velocity coupling
- k-ε, k-ω, and LES turbulence models
- Parallel computing with OpenMP/MPI
- VTK output for visualization in ParaView

## Installation

### Prerequisites
- GFortran >= 7.0
- CMake >= 3.10 or GNU Make
- LAPACK/BLAS libraries
- Python >= 3.7 (for utilities)

### Building from Source

Using Make:
```bash
git clone <repository>
cd cfd_solver
make
```

Using CMake:
```bash
mkdir build && cd build
cmake ..
make
```

For parallel builds with OpenMP:
```bash
make omp
```

## Quick Start

### 1. Prepare Your Mesh

Create a mesh file in one of the supported formats:
- Native format (.dat)
- Gmsh format (.msh)
- VTK format (.vtk)

Or use the mesh converter:
```bash
python scripts/mesh_converter.py create --nx 41 --ny 41 cavity_mesh.vtk
```

### 2. Create Configuration File

Create an input.yaml file:
```yaml
case_name: my_simulation
mesh_file: mesh.vtk
output_dir: results

# Physical properties
density: 1.0
viscosity: 0.01

# Solver settings
steady_state: false
dt_initial: 0.01
max_time: 10.0
```

### 3. Run Simulation

```bash
./cfd_solver input.yaml
```

### 4. Visualize Results

Open results in ParaView or use the plotting script:
```bash
python scripts/plot_results.py results/
```

## Configuration

### Basic Parameters

| Parameter | Description | Default |
|-----------|-------------|---------|
| `case_name` | Simulation name | "default_case" |
| `mesh_file` | Path to mesh file | "mesh.dat" |
| `output_dir` | Output directory | "output" |
| `ndim` | Dimensions (2 or 3) | 2 |
| `steady_state` | Steady or transient | false |

### Physical Properties

| Parameter | Description | Units |
|-----------|-------------|-------|
| `density` | Fluid density | kg/m³ |
| `viscosity` | Dynamic viscosity | Pa·s |
| `thermal_conductivity` | Thermal conductivity | W/(m·K) |
| `specific_heat` | Specific heat | J/(kg·K) |

### Numerical Schemes

#### Spatial Discretization
- `upwind`: First-order upwind
- `central`: Central differencing
- `quick`: QUICK scheme
- `tvd`: Total Variation Diminishing

#### Temporal Discretization
- `euler_explicit`: Explicit Euler
- `euler_implicit`: Implicit Euler
- `rk2`: 2nd-order Runge-Kutta
- `rk4`: 4th-order Runge-Kutta
- `crank_nicolson`: Crank-Nicolson

#### Pressure-Velocity Coupling
- `SIMPLE`: Semi-Implicit Method for Pressure-Linked Equations
- `SIMPLEC`: SIMPLE-Consistent
- `PISO`: Pressure-Implicit with Splitting of Operators

### Turbulence Models

Enable turbulence modeling:
```yaml
turbulence_enabled: true
turbulence_model: k-epsilon
```

Available models:
- `k-epsilon`: Standard k-ε model
- `k-omega`: k-ω model
- `les`: Large Eddy Simulation
- `rans`: Reynolds-Averaged Navier-Stokes

## Running Simulations

### Command Line Usage

Basic usage:
```bash
./cfd_solver [options] input_file
```

Options:
- `-h, --help`: Show help message
- `-v, --version`: Show version
- `-p, --parallel`: Enable parallel execution
- `-n, --nprocs`: Number of processors

### Monitoring Progress

The solver outputs progress information:
```
INFO: Starting time integration...
INFO: Timestep 100, Time = 1.000000, dt = 0.010000
  Inner iteration 1, Residual = 1.234567e-03
  Inner iteration 10, Residual = 5.678901e-06
INFO: Written solution to: results/my_simulation00000100.vtk
```

### Convergence Criteria

For steady-state simulations, convergence is achieved when:
```
||R|| < tolerance
```

Where R is the residual vector and tolerance is specified in the configuration.

## Post-Processing

### Using ParaView

1. Open ParaView
2. File → Open → Select VTK files
3. Apply filters for visualization:
   - Contours
   - Streamlines
   - Vectors
   - Slices

### Using Python Scripts

Plot contours:
```bash
python scripts/plot_results.py results/solution00100.vtk --type contour --variable pressure
```

Create animation:
```bash
python scripts/plot_results.py results/ --type animation --output flow.gif
```

Plot convergence:
```bash
python scripts/plot_results.py solver.log --type convergence
```

### Extracting Data

Extract line data:
```python
import pandas as pd
df = pd.read_csv('results/solution.csv')
# Process data...
```

## Troubleshooting

### Common Issues

#### 1. Convergence Problems
- Reduce time step
- Adjust relaxation factors
- Check boundary conditions
- Refine mesh in high-gradient regions

#### 2. Memory Issues
- Use iterative solvers
- Enable parallel execution
- Reduce output frequency

#### 3. Numerical Instability
- Check CFL number (should be < 1)
- Use implicit time stepping
- Apply under-relaxation

### Error Messages

| Error | Cause | Solution |
|-------|-------|----------|
| "Negative cell volumes" | Invalid mesh | Check mesh quality |
| "Divergence detected" | Numerical instability | Reduce time step |
| "Matrix singular" | Ill-posed problem | Check boundary conditions |

### Getting Help

1. Check the theory manual for numerical details
2. Review example cases
3. Submit issues on GitHub
4. Contact support team

## Best Practices

### Mesh Quality
- Maintain aspect ratio < 10
- Ensure smooth transitions
- Check for negative volumes
- Use boundary layers for wall-bounded flows

### Time Step Selection
```
dt < CFL * min(dx/|u|, dx²/ν)
```

### Relaxation Factors
- Velocity: 0.7
- Pressure: 0.3
- Turbulence: 0.8

### Output Management
- Save every 100-1000 timesteps
- Use binary formats for large cases
- Enable compression when possible