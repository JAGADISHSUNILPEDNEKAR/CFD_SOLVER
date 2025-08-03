cmake_minimum_required(VERSION 3.10)
project(CFD_Solver Fortran)

# Set Fortran compiler flags
set(CMAKE_Fortran_FLAGS_DEBUG "-g -O0 -Wall -fcheck=all -fbacktrace -ffpe-trap=invalid,zero,overflow")
set(CMAKE_Fortran_FLAGS_RELEASE "-O3 -march=native")

# Find required packages
find_package(LAPACK REQUIRED)
find_package(BLAS REQUIRED)
find_package(OpenMP)

# Set module directory
set(CMAKE_Fortran_MODULE_DIRECTORY ${CMAKE_BINARY_DIR}/modules)

# Source files
set(MODULE_SOURCES
    src/modules/constants_mod.f90
    src/modules/types_mod.f90
    src/modules/utils_mod.f90
    src/modules/parallel_mod.f90
    src/modules/mesh_mod.f90
    src/modules/boundary_conditions_mod.f90
    src/modules/turbulence_mod.f90
    src/modules/io_mod.f90
    src/modules/solver_mod.f90
)

set(SOLVER_SOURCES
    src/solvers/pressure_velocity_coupling.f90
    src/solvers/simple_algorithm.f90
    src/solvers/piso_algorithm.f90
    src/solvers/time_integration.f90
)

set(TURBULENCE_SOURCES
    src/turbulence/k_epsilon_model.f90
    src/turbulence/les_model.f90
    src/turbulence/rans_model.f90
)

set(POSTPROCESSING_SOURCES
    src/postprocessing/vtk_writer.f90
    src/postprocessing/csv_writer.f90
    src/postprocessing/diagnostics.f90
)

set(MAIN_SOURCE src/main.f90)

# Create library for modules
add_library(cfd_modules STATIC ${MODULE_SOURCES})
target_link_libraries(cfd_modules ${LAPACK_LIBRARIES} ${BLAS_LIBRARIES})

# Create library for solvers
add_library(cfd_solvers STATIC ${SOLVER_SOURCES})
target_link_libraries(cfd_solvers cfd_modules)

# Create library for turbulence models
add_library(cfd_turbulence STATIC ${TURBULENCE_SOURCES})
target_link_libraries(cfd_turbulence cfd_modules)

# Create library for postprocessing
add_library(cfd_postprocessing STATIC ${POSTPROCESSING_SOURCES})
target_link_libraries(cfd_postprocessing cfd_modules)

# Create executable
add_executable(cfd_solver ${MAIN_SOURCE})
target_link_libraries(cfd_solver 
    cfd_modules 
    cfd_solvers 
    cfd_turbulence 
    cfd_postprocessing
    ${LAPACK_LIBRARIES} 
    ${BLAS_LIBRARIES}
)

# OpenMP support
if(OpenMP_Fortran_FOUND)
    target_link_libraries(cfd_solver OpenMP::OpenMP_Fortran)
    target_compile_options(cfd_solver PRIVATE ${OpenMP_Fortran_FLAGS})
endif()

# Installation
install(TARGETS cfd_solver DESTINATION bin)
install(DIRECTORY examples/ DESTINATION share/cfd_solver/examples)
install(DIRECTORY docs/ DESTINATION share/cfd_solver/docs)

# Testing
enable_testing()
add_subdirectory(tests)

# Create output directories
file(MAKE_DIRECTORY ${CMAKE_BINARY_DIR}/output)