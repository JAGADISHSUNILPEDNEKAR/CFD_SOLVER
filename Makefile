# CFD Solver Makefile

# Compiler settings
FC = gfortran
FFLAGS = -O3 -Wall -fcheck=all -fbacktrace
FFLAGS_DEBUG = -g -O0 -Wall -fcheck=all -fbacktrace -ffpe-trap=invalid,zero,overflow
FFLAGS_OMP = -fopenmp
LDFLAGS = -llapack -lblas

# Directories
SRCDIR = src
MODDIR = src/modules
SOLVDIR = src/solvers
TURBDIR = src/turbulence
POSTDIR = src/postprocessing
OBJDIR = obj
BINDIR = bin

# Create directories if they don't exist
$(shell mkdir -p $(OBJDIR) $(BINDIR))

# Source files
MODULES = $(MODDIR)/constants_mod.f90 \
          $(MODDIR)/types_mod.f90 \
          $(MODDIR)/utils_mod.f90 \
          $(MODDIR)/parallel_mod.f90 \
          $(MODDIR)/mesh_mod.f90 \
          $(MODDIR)/boundary_conditions_mod.f90 \
          $(MODDIR)/turbulence_mod.f90 \
          $(MODDIR)/io_mod.f90 \
          $(MODDIR)/solver_mod.f90

SOLVERS = $(SOLVDIR)/pressure_velocity_coupling.f90 \
          $(SOLVDIR)/simple_algorithm.f90 \
          $(SOLVDIR)/piso_algorithm.f90 \
          $(SOLVDIR)/time_integration.f90

TURBULENCE = $(TURBDIR)/k_epsilon_model.f90 \
               $(TURBDIR)/les_model.f90 \
               $(TURBDIR)/rans_model.f90

POSTPROC = $(POSTDIR)/vtk_writer.f90 \
           $(POSTDIR)/csv_writer.f90 \
           $(POSTDIR)/diagnostics.f90

MAIN = $(SRCDIR)/main.f90

# Object files
MODULE_OBJS = $(patsubst $(MODDIR)/%.f90,$(OBJDIR)/%.o,$(MODULES))
SOLVER_OBJS = $(patsubst $(SOLVDIR)/%.f90,$(OBJDIR)/%.o,$(SOLVERS))
TURB_OBJS = $(patsubst $(TURBDIR)/%.f90,$(OBJDIR)/%.o,$(TURBULENCE))
POST_OBJS = $(patsubst $(POSTDIR)/%.f90,$(OBJDIR)/%.o,$(POSTPROC))
MAIN_OBJ = $(OBJDIR)/main.o

ALL_OBJS = $(MODULE_OBJS) $(SOLVER_OBJS) $(TURB_OBJS) $(POST_OBJS) $(MAIN_OBJ)

# Executable
EXEC = $(BINDIR)/cfd_solver

# Default target
all: $(EXEC)

# Debug build
debug: FFLAGS = $(FFLAGS_DEBUG)
debug: $(EXEC)

# OpenMP build
omp: FFLAGS += $(FFLAGS_OMP)
omp: LDFLAGS += $(FFLAGS_OMP)
omp: $(EXEC)

# Link executable
$(EXEC): $(ALL_OBJS)
	$(FC) $(FFLAGS) -o $@ $^ $(LDFLAGS)

# Compile modules (order matters due to dependencies)
$(OBJDIR)/constants_mod.o: $(MODDIR)/constants_mod.f90
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/types_mod.o: $(MODDIR)/types_mod.f90 $(OBJDIR)/constants_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/utils_mod.o: $(MODDIR)/utils_mod.f90 $(OBJDIR)/constants_mod.o $(OBJDIR)/types_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/parallel_mod.o: $(MODDIR)/parallel_mod.f90 $(OBJDIR)/constants_mod.o $(OBJDIR)/types_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/mesh_mod.o: $(MODDIR)/mesh_mod.f90 $(OBJDIR)/constants_mod.o $(OBJDIR)/types_mod.o $(OBJDIR)/utils_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/boundary_conditions_mod.o: $(MODDIR)/boundary_conditions_mod.f90 $(OBJDIR)/constants_mod.o $(OBJDIR)/types_mod.o $(OBJDIR)/mesh_mod.o $(OBJDIR)/utils_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/turbulence_mod.o: $(MODDIR)/turbulence_mod.f90 $(OBJDIR)/constants_mod.o $(OBJDIR)/types_mod.o $(OBJDIR)/mesh_mod.o $(OBJDIR)/utils_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/io_mod.o: $(MODDIR)/io_mod.f90 $(OBJDIR)/constants_mod.o $(OBJDIR)/types_mod.o $(OBJDIR)/mesh_mod.o $(OBJDIR)/utils_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

$(OBJDIR)/solver_mod.o: $(MODDIR)/solver_mod.f90 $(OBJDIR)/constants_mod.o $(OBJDIR)/types_mod.o $(OBJDIR)/mesh_mod.o $(OBJDIR)/boundary_conditions_mod.o $(OBJDIR)/turbulence_mod.o $(OBJDIR)/utils_mod.o $(OBJDIR)/parallel_mod.o
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

# Compile solver files
$(OBJDIR)/%.o: $(SOLVDIR)/%.f90 $(MODULE_OBJS)
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

# Compile turbulence files
$(OBJDIR)/%.o: $(TURBDIR)/%.f90 $(MODULE_OBJS)
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

# Compile postprocessing files
$(OBJDIR)/%.o: $(POSTDIR)/%.f90 $(MODULE_OBJS)
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

# Compile main program
$(OBJDIR)/main.o: $(SRCDIR)/main.f90 $(MODULE_OBJS)
	$(FC) $(FFLAGS) -c -o $@ $< -J$(OBJDIR)

# Clean
clean:
	rm -rf $(OBJDIR)/*.o $(OBJDIR)/*.mod $(BINDIR)/*

# Install
install: $(EXEC)
	cp $(EXEC) /usr/local/bin/

# Run tests
test: $(EXEC)
	cd tests && ../scripts/run_tests.sh

.PHONY: all debug omp clean install test