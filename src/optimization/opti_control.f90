module mod_opti_control
    use mod_opti_simulation
    use mod_optimization
    use mod_rosenbrock

    implicit none

    type :: opti_control
        type(optimization) :: opt
    contains
        procedure :: init => init_opti_control
        procedure :: optimize
    end type

contains
    subroutine init_opti_control(self, opt)
        class(opti_control), intent(inout) :: self
        type(optimization), intent(in) :: opt

        self%opt = opt
    end subroutine

    subroutine optimize(self, sim, error)
        class(opti_control), intent(inout) :: self
        type(opti_simulation), intent(inout) :: sim
        type(error_type), allocatable, intent(out) :: error

        type(rosenbrock) :: rosen
        logical, allocatable :: mask_basin(:)
        integer :: i

        allocate(mask_basin(sim%basin_tree%nbasin))
        mask_basin(:) = .true.

        call rosen%init(sim, self%opt, mask_basin, error)
        if (allocated(error)) return

        if (self%opt%selected_basins == "all") then
            call rosen%rosace_argum_tol_opt(1e-6)
            sim%basin_tree%basins(:) = rosen%sim%basin_tree%basins(:)
        else if (self%opt%selected_basins == "independent") then
            do i = 1, sim%basin_tree%nbasin
                mask_basin(:) = .false.
                mask_basin(i) = .true.
                call rosen%update_mask(mask_basin, error)
                if (allocated(error)) return
                call rosen%rosace_argum_tol_opt(1e-6)
                sim%basin_tree%basins(i) = &
                    rosen%sim%basin_tree%basins(i)
            enddo
        else if (self%opt%selected_basins == "strahler") then
            do i = 1, maxval(sim%basin_tree%basins(:)%strahler_order)
                mask_basin(:) = .false.
                where(sim%basin_tree%basins(:)%strahler_order == i)  &
                    mask_basin(:) = .true.
                call rosen%update_mask(mask_basin, error)
                if (allocated(error)) return
                call rosen%rosace_argum_tol_opt(1e-6)
                where(sim%basin_tree%basins(:)%strahler_order == i) &
                    sim%basin_tree%basins(:) = &
                        rosen%sim%basin_tree%basins(:)
            enddo
        endif

        ! Last run with the latest computed parameters
        call sim%run()
        call sim%set_criteria()
        call sim%set_opti_criteria(rosen%iopti_start, rosen%iopti_end)
    end subroutine

end module mod_opti_control