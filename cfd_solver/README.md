# CFD Solver

A robust Computational Fluid Dynamics (CFD) solver for solving the Navier-Stokes equations with turbulence modeling capabilities.

## Features

- **2D and 3D Flow Simulation**: Solve incompressible and compressible flows
- **Multiple Discretization Schemes**: Upwind, Central, QUICK, TVD
- **Pressure-Velocity Coupling**: SIMPLE, SIMPLEC, PISO algorithms
- **Turbulence Models**: k-ε, k-ω, LES, RANS
- **Parallel Computing**: OpenMP and MPI support
- **Flexible I/O**: VTK, CSV, HDF5 formats
- **Modular Architecture**: Easy to extend with new physics

## Requirements

### System Requirements
- GCC/GFortran (>= 7.0)
- CMake (>= 3.10) or GNU Make
- LAPACK/BLAS libraries
- OpenMP (optional)
- MPI (optional)

### Python Requirements (for utilities)
- Python >= 3.7
- NumPy, SciPy, Matplotlib
- See `requirements.txt` for full list

## Installation

### Using Make
```bash
git clone https://github.com/example/cfd_solver.git
cd cfd_solver
make
make install
```

### Using CMake
```bash
git clone https://github.com/example/cfd_solver.git
cd cfd_solver
mkdir build && cd build
cmake ..
make
make install
```

### With OpenMP Support
```bash
make omp
# or with CMake
cmake -DOpenMP_Fortran_FOUND=ON ..
```

## Quick Start

1. **Prepare your mesh file** (native format, Gmsh, or VTK)

2. **Create a configuration file** (e.g., `input.yaml`):
```yaml
case_name: lid_driven_cavity
mesh_file: cavity.msh
output_dir: output

# Physical properties
density: 1.0
viscosity: 0.01

# Solver settings
steady_state: true
pressure_velocity_coupling: SIMPLE
convergence_tolerance: 1.0e-6

# Output
output_format: vtk
output_frequency: 100
```

3. **Run the solver**:
```bash
cfd_solver input.yaml
```

4. **Visualize results** using ParaView or the included Python scripts:
```bash
python scripts/plot_results.py output/
```

## Examples

### Lid-Driven Cavity
```bash
cd examples/lid_driven_cavity
../../bin/cfd_solver input.yaml
```

### Channel Flow with Turbulence
```bash
cd examples/channel_flow
../../bin/cfd_solver input.yaml
```

## Testing

Run the test suite:
```bash
make test
# or
cd tests && ./run_tests.sh
```

## Documentation

- User Guide: `docs/user_guide.md`
- Developer Guide: `docs/developer_guide.md`
- Theory Manual: `docs/theory_manual.md`
- API Reference: `docs/api_reference.md`

## Project Structure

```
cfd_solver/
├── src/               # Source code
│   ├── modules/       # Core modules
│   ├── solvers/       # Numerical solvers
│   ├── turbulence/    # Turbulence models
│   └── postprocessing/# Output routines
├── tests/             # Test cases
├── examples/          # Example problems
├── docs/              # Documentation
└── scripts/           # Python utilities
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Based on computational methods from Patankar, Versteeg & Malalasekera
- Turbulence modeling approaches from Pope and Wilcox
- Numerical schemes from Ferziger & Perić

## Contact

For questions or support, please open an issue on GitHub or contact the development team.