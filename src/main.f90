program cfd_solver
    use constants_mod
    use types_mod
    use mesh_mod
    use solver_mod
    use boundary_conditions_mod
    use turbulence_mod
    use io_mod
    use utils_mod
    use parallel_mod
    
    implicit none
    
    ! Main program variables
    type(mesh_type) :: mesh
    type(solution_type) :: solution
    type(solver_config) :: config
    type(boundary_conditions_type) :: bc
    type(turbulence_model_type) :: turb_model
    
    character(len=256) :: input_file
    integer :: ierr, timestep
    real(dp) :: time, dt, max_time
    logical :: converged
    
    ! Initialize parallel environment
    call parallel_init()
    
    ! Get command line arguments
    call get_command_argument(1, input_file)
    if (len_trim(input_file) == 0) then
        input_file = "input.yaml"
    end if
    
    ! Read configuration
    call read_config(input_file, config)
    
    ! Initialize logging
    call init_logging(config%log_level)
    
    ! Read mesh
    call read_mesh(config%mesh_file, mesh)
    call log_info("Mesh loaded: " // trim(config%mesh_file))
    call log_info("Number of cells: " // int2str(mesh%ncells))
    
    ! Allocate solution arrays
    call allocate_solution(solution, mesh, config)
    
    ! Initialize boundary conditions
    call init_boundary_conditions(bc, mesh, config)
    
    ! Initialize turbulence model
    if (config%turbulence_enabled) then
        call init_turbulence_model(turb_model, config%turbulence_model, mesh)
    end if
    
    ! Set initial conditions
    call set_initial_conditions(solution, mesh, config)
    
    ! Initialize solver
    call init_solver(config)
    
    ! Time integration loop
    time = 0.0_dp
    timestep = 0
    max_time = config%max_time
    dt = config%dt_initial
    
    call log_info("Starting time integration...")
    
    do while (time < max_time .and. timestep < config%max_timesteps)
        timestep = timestep + 1
        
        ! Adaptive time stepping
        if (config%adaptive_dt) then
            dt = compute_timestep(solution, mesh, config)
        end if
        
        ! Log progress
        if (mod(timestep, config%log_frequency) == 0) then
            call log_info("Timestep " // int2str(timestep) // &
                         ", Time = " // real2str(time) // &
                         ", dt = " // real2str(dt))
        end if
        
        ! Solve one timestep
        call solve_timestep(solution, mesh, bc, turb_model, config, dt, converged)
        
        ! Check convergence for steady-state problems
        if (config%steady_state .and. converged) then
            call log_info("Steady-state solution converged at timestep " // int2str(timestep))
            exit
        end if
        
        ! Update time
        time = time + dt
        
        ! Write output
        if (mod(timestep, config%output_frequency) == 0) then
            call write_solution(solution, mesh, timestep, time, config)
        end if
        
        ! Write diagnostics
        if (mod(timestep, config%diagnostic_frequency) == 0) then
            call write_diagnostics(solution, mesh, timestep, time)
        end if
    end do
    
    ! Final output
    call write_solution(solution, mesh, timestep, time, config)
    call write_final_report(solution, mesh, timestep, time)
    
    ! Cleanup
    call deallocate_solution(solution)
    call deallocate_mesh(mesh)
    if (config%turbulence_enabled) then
        call cleanup_turbulence_model(turb_model)
    end if
    
    call log_info("Simulation completed successfully!")
    
    ! Finalize parallel environment
    call parallel_finalize()
    
end program cfd_solver