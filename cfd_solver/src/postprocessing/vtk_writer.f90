module vtk_writer_mod
    use constants_mod
    use types_mod
    use mesh_mod
    implicit none
    
    private
    public :: write_vtk_unstructured, write_vtk_structured
    
contains
    
    subroutine write_vtk_unstructured(filename, mesh, solution, time)
        character(len=*), intent(in) :: filename
        type(mesh_type), intent(in) :: mesh
        type(solution_type), intent(in) :: solution
        real(dp), intent(in) :: time
        
        integer :: unit_num, ierr
        integer :: i, j, cell_type, npoints_per_cell
        
        open(newunit=unit_num, file=filename, status='replace', iostat=ierr)
        if (ierr /= 0) then
            print *, "Error opening VTK file: ", trim(filename)
            return
        end if
        
        ! VTK header
        write(unit_num, '(A)') '# vtk DataFile Version 3.0'
        write(unit_num, '(A,F12.6)') 'CFD Solution at time = ', time
        write(unit_num, '(A)') 'ASCII'
        write(unit_num, '(A)') 'DATASET UNSTRUCTURED_GRID'
        
        ! Points
        write(unit_num, '(A,I0,A)') 'POINTS ', mesh%nnodes, ' double'
        do i = 1, mesh%nnodes
            write(unit_num, '(3E16.8)') mesh%x(i), mesh%y(i), mesh%z(i)
        end do
        write(unit_num, *)
        
        ! Cells
        if (mesh%ndim == 2) then
            cell_type = 9  ! VTK_QUAD
            npoints_per_cell = 4
        else
            cell_type = 12  ! VTK_HEXAHEDRON
            npoints_per_cell = 8
        end if
        
        write(unit_num, '(A,I0,X,I0)') 'CELLS ', mesh%ncells, &
            mesh%ncells * (npoints_per_cell + 1)
        
        do i = 1, mesh%ncells
            write(unit_num, '(I0)', advance='no') npoints_per_cell
            do j = 1, npoints_per_cell
                if (mesh%cell_nodes(i,j) > 0) then
                    write(unit_num, '(X,I0)', advance='no') mesh%cell_nodes(i,j) - 1
                end if
            end do
            write(unit_num, *)
        end do
        write(unit_num, *)
        
        ! Cell types
        write(unit_num, '(A,I0)') 'CELL_TYPES ', mesh%ncells
        do i = 1, mesh%ncells
            write(unit_num, '(I0)') cell_type
        end do
        write(unit_num, *)
        
        ! Cell data
        write(unit_num, '(A,I0)') 'CELL_DATA ', mesh%ncells
        
        ! Velocity vector
        write(unit_num, '(A)') 'VECTORS velocity double'
        do i = 1, mesh%ncells
            write(unit_num, '(3E16.8)') solution%u(i), solution%v(i), solution%w(i)
        end do
        write(unit_num, *)
        
        ! Pressure scalar
        write(unit_num, '(A)') 'SCALARS pressure double 1'
        write(unit_num, '(A)') 'LOOKUP_TABLE default'
        do i = 1, mesh%ncells
            write(unit_num, '(E16.8)') solution%p(i)
        end do
        write(unit_num, *)
        
        ! Temperature scalar
        write(unit_num, '(A)') 'SCALARS temperature double 1'
        write(unit_num, '(A)') 'LOOKUP_TABLE default'
        do i = 1, mesh%ncells
            write(unit_num, '(E16.8)') solution%T(i)
        end do
        write(unit_num, *)
        
        ! Density scalar
        write(unit_num, '(A)') 'SCALARS density double 1'
        write(unit_num, '(A)') 'LOOKUP_TABLE default'
        do i = 1, mesh%ncells
            write(unit_num, '(E16.8)') solution%rho(i)
        end do
        write(unit_num, *)
        
        ! Velocity magnitude
        write(unit_num, '(A)') 'SCALARS velocity_magnitude double 1'
        write(unit_num, '(A)') 'LOOKUP_TABLE default'
        do i = 1, mesh%ncells
            write(unit_num, '(E16.8)') sqrt(solution%u(i)**2 + solution%v(i)**2 + solution%w(i)**2)
        end do
        write(unit_num, *)
        
        ! Turbulence quantities if available
        if (allocated(solution%k)) then
            write(unit_num, '(A)') 'SCALARS turbulent_kinetic_energy double 1'
            write(unit_num, '(A)') 'LOOKUP_TABLE default'
            do i = 1, mesh%ncells
                write(unit_num, '(E16.8)') solution%k(i)
            end do
            write(unit_num, *)
        end if
        
        if (allocated(solution%epsilon)) then
            write(unit_num, '(A)') 'SCALARS turbulent_dissipation double 1'
            write(unit_num, '(A)') 'LOOKUP_TABLE default'
            do i = 1, mesh%ncells
                write(unit_num, '(E16.8)') solution%epsilon(i)
            end do
            write(unit_num, *)
        end if
        
        if (allocated(solution%mut)) then
            write(unit_num, '(A)') 'SCALARS turbulent_viscosity double 1'
            write(unit_num, '(A)') 'LOOKUP_TABLE default'
            do i = 1, mesh%ncells
                write(unit_num, '(E16.8)') solution%mut(i)
            end do
            write(unit_num, *)
        end if
        
        close(unit_num)
        
    end subroutine write_vtk_unstructured
    
    subroutine write_vtk_structured(filename, nx, ny, nz, x, y, z, solution, time)
        character(len=*), intent(in) :: filename
        integer, intent(in) :: nx, ny, nz
        real(dp), intent(in) :: x(:), y(:), z(:)
        type(solution_type), intent(in) :: solution
        real(dp), intent(in) :: time
        
        integer :: unit_num, ierr
        integer :: i, j, k, idx
        
        open(newunit=unit_num, file=filename, status='replace', iostat=ierr)
        if (ierr /= 0) then
            print *, "Error opening VTK file: ", trim(filename)
            return
        end if
        
        ! VTK header
        write(unit_num, '(A)') '# vtk DataFile Version 3.0'
        write(unit_num, '(A,F12.6)') 'CFD Solution at time = ', time
        write(unit_num, '(A)') 'ASCII'
        write(unit_num, '(A)') 'DATASET STRUCTURED_GRID'
        write(unit_num, '(A,3I6)') 'DIMENSIONS ', nx, ny, nz
        write(unit_num, '(A,I0,A)') 'POINTS ', nx*ny*nz, ' double'
        
        ! Write points
        do k = 1, nz
            do j = 1, ny
                do i = 1, nx
                    write(unit_num, '(3E16.8)') x(i), y(j), z(k)
                end do
            end do
        end do
        write(unit_num, *)
        
        ! Point data
        write(unit_num, '(A,I0)') 'POINT_DATA ', nx*ny*nz
        
        ! Velocity vector
        write(unit_num, '(A)') 'VECTORS velocity double'
        idx = 0
        do k = 1, nz
            do j = 1, ny
                do i = 1, nx
                    idx = idx + 1
                    write(unit_num, '(3E16.8)') solution%u(idx), solution%v(idx), solution%w(idx)
                end do
            end do
        end do
        write(unit_num, *)
        
        ! Pressure scalar
        write(unit_num, '(A)') 'SCALARS pressure double 1'
        write(unit_num, '(A)') 'LOOKUP_TABLE default'
        idx = 0
        do k = 1, nz
            do j = 1, ny
                do i = 1, nx
                    idx = idx + 1
                    write(unit_num, '(E16.8)') solution%p(idx)
                end do
            end do
        end do
        
        close(unit_num)
        
    end subroutine write_vtk_structured
    
end module vtk_writer_mod