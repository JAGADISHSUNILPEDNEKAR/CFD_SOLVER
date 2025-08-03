program test_mesh
    use constants_mod
    use types_mod
    use mesh_mod
    implicit none
    
    type(mesh_type) :: mesh
    integer :: test_passed, test_failed
    
    test_passed = 0
    test_failed = 0
    
    print *, "Testing Mesh Module"
    print *, "==================="
    
    ! Test 1: Create simple 2D mesh
    call test_create_2d_mesh(test_passed, test_failed)
    
    ! Test 2: Mesh metrics computation
    call test_mesh_metrics(test_passed, test_failed)
    
    ! Test 3: Neighbor finding
    call test_find_neighbors(test_passed, test_failed)
    
    ! Summary
    print *, ""
    print *, "Test Summary:"
    print *, "  Passed:", test_passed
    print *, "  Failed:", test_failed
    
    if (test_failed == 0) then
        print *, "All tests passed!"
        stop 0
    else
        print *, "Some tests failed!"
        stop 1
    end if
    
contains
    
    subroutine test_create_2d_mesh(passed, failed)
        integer, intent(inout) :: passed, failed
        type(mesh_type) :: test_mesh
        
        print *, "Test: Create 2D mesh"
        
        ! Create a simple 2x2 quad mesh
        test_mesh%ndim = 2
        test_mesh%nnodes = 9
        test_mesh%ncells = 4
        test_mesh%nfaces = 12
        
        call allocate_mesh(test_mesh)
        
        ! Define nodes (3x3 grid)
        test_mesh%x = [0.0, 0.5, 1.0, 0.0, 0.5, 1.0, 0.0, 0.5, 1.0]
        test_mesh%y = [0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 1.0, 1.0, 1.0]
        test_mesh%z = 0.0
        
        ! Define cells (quads)
        test_mesh%cell_nodes(1,:) = [1, 2, 5, 4]
        test_mesh%cell_nodes(2,:) = [2, 3, 6, 5]
        test_mesh%cell_nodes(3,:) = [4, 5, 8, 7]
        test_mesh%cell_nodes(4,:) = [5, 6, 9, 8]
        
        ! Compute metrics
        call compute_mesh_metrics(test_mesh)
        
        ! Check cell centers
        if (abs(test_mesh%cell_center(1,1) - 0.25) < eps .and. &
            abs(test_mesh%cell_center(1,2) - 0.25) < eps) then
            print *, "  ✓ Cell centers correct"
            passed = passed + 1
        else
            print *, "  ✗ Cell centers incorrect"
            failed = failed + 1
        end if
        
        ! Check cell volumes (areas in 2D)
        if (abs(test_mesh%cell_volume(1) - 0.25) < eps) then
            print *, "  ✓ Cell volumes correct"
            passed = passed + 1
        else
            print *, "  ✗ Cell volumes incorrect"
            print *, "    Expected: 0.25, Got:", test_mesh%cell_volume(1)
            failed = failed + 1
        end if
        
        call deallocate_mesh(test_mesh)
        
    end subroutine test_create_2d_mesh
    
    subroutine test_mesh_metrics(passed, failed)
        integer, intent(inout) :: passed, failed
        type(mesh_type) :: test_mesh
        
        print *, "Test: Mesh metrics"
        
        ! Create simple mesh
        test_mesh%ndim = 2
        test_mesh%nnodes = 4
        test_mesh%ncells = 1
        test_mesh%nfaces = 4
        
        call allocate_mesh(test_mesh)
        
        ! Unit square
        test_mesh%x = [0.0, 1.0, 1.0, 0.0]
        test_mesh%y = [0.0, 0.0, 1.0, 1.0]
        test_mesh%z = 0.0
        
        test_mesh%cell_nodes(1,:) = [1, 2, 3, 4]
        
        ! Define faces
        test_mesh%face_nodes(1,:) = [1, 2, 0, 0]
        test_mesh%face_nodes(2,:) = [2, 3, 0, 0]
        test_mesh%face_nodes(3,:) = [3, 4, 0, 0]
        test_mesh%face_nodes(4,:) = [4, 1, 0, 0]
        
        call compute_mesh_metrics(test_mesh)
        
        ! Check face normals
        if (abs(test_mesh%face_normal(1,1) - 0.0) < eps .and. &
            abs(test_mesh%face_normal(1,2) - (-1.0)) < eps) then
            print *, "  ✓ Face normals correct"
            passed = passed + 1
        else
            print *, "  ✗ Face normals incorrect"
            failed = failed + 1
        end if
        
        call deallocate_mesh(test_mesh)
        
    end subroutine test_mesh_metrics
    
    subroutine test_find_neighbors(passed, failed)
        integer, intent(inout) :: passed, failed
        
        print *, "Test: Find neighbors"
        print *, "  (Not implemented)"
        
    end subroutine test_find_neighbors
    
end program test_mesh