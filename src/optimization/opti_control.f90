module mod_opti_control
    use mod_simulation
    use mod_rosenbrock
    use mod_optimization
    use mod_criteria, only : criteria_groundwater, criteria_riverflow
    use mod_simulation_control, only : compute_criteria

    implicit none

    type(rosenbrock) :: rosen

    type :: opti_control 
        type(criteria_groundwater), allocatable :: crit_gw(:)
        type(criteria_riverflow), allocatable :: crit_river(:)
    contains
        procedure :: init => init_opti_control
        procedure :: set_criteria
    end type

contains

    subroutine init_opti_control(self, nbasin)
        class(opti_control), intent(inout) :: self
        integer, intent(in) :: nbasin

        if (allocated(self%crit_gw)) deallocate(self%crit_gw)
        allocate(self%crit_gw(nbasin))
        if (allocated(self%crit_river)) deallocate(self%crit_river)
        allocate(self%crit_river(nbasin))
    end subroutine

    subroutine set_criteria(self)
        class(opti_control), intent(inout) :: self

        call compute_criteria( &
            self%crit_river, self%crit_gw, &
            rosen%iopti_start, rosen%iopti_end &
        )
    end subroutine set_criteria

    subroutine optimize(sim, opt, error)
        type(simulation), intent(inout) :: sim
        type(optimization), intent(in) :: opt
        type(error_type), allocatable, intent(out) :: error

        logical, allocatable :: mask_basin(:)
        integer :: i

        allocate(mask_basin(sim%basin_tree%nbasin))
        mask_basin(:) = .true.

        call rosen%init(sim, opt, mask_basin, error)
        if (allocated(error)) return

        if (opt%selected_basins == "all") then
            call rosen%rosace_argum_tol_opt(1e-6)
            sim%basin_tree%basins(:) = rosen%sim%basin_tree%basins(:)
        else if (opt%selected_basins == "independent") then
            do i = 1, sim%basin_tree%nbasin
                mask_basin(:) = .false.
                mask_basin(i) = .true.
                call rosen%update_mask(mask_basin, error)
                if (allocated(error)) return
                call rosen%rosace_argum_tol_opt(1e-6)
                sim%basin_tree%basins(i) = rosen%sim%basin_tree%basins(i)
            enddo
        else if (opt%selected_basins == "strahler") then
            do i = 1, maxval(sim%basin_tree%basins(:)%strahler_order)
                mask_basin(:) = .false.
                where(sim%basin_tree%basins(:)%strahler_order == i) mask_basin(:) = .true.
                call rosen%update_mask(mask_basin, error)
                if (allocated(error)) return
                call rosen%rosace_argum_tol_opt(1e-6)
                where(sim%basin_tree%basins(:)%strahler_order == i) sim%basin_tree%basins(:) = rosen%sim%basin_tree%basins(:)
            enddo
        endif
    end subroutine

end module mod_opti_control