module mod_simulation_control
    use mod_criteria
    use mod_simulation
    use mod_inputs_control, only : riverobs, groundwaterobs, rainfall, pet
    use mod_outputs_control, only : riverflow, watertable

    type :: simulation_control
        type(simulation) :: sim
        type(criteria_riverflow), allocatable :: crit_river(:)
        type(criteria_groundwater), allocatable :: crit_gw(:)
    contains
        procedure :: init => init_simulation_control
        procedure :: set_criteria
    end type

contains
    subroutine init_simulation_control(self, basin_tree)
        class(simulation_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree

        call self%sim%init(rainfall, pet, basin_tree)
        if (allocated(self%crit_gw)) deallocate(self%crit_gw)
        allocate(self%crit_gw(basin_tree%nbasin))
        if (allocated(self%crit_river)) deallocate(self%crit_river)
        allocate(self%crit_river(basin_tree%nbasin))
    end subroutine

    subroutine set_criteria(self)
        class(simulation_control), intent(inout) :: self

        call compute_criteria(self%crit_river, self%crit_gw)
    end subroutine set_criteria
    
    subroutine compute_criteria(crit_river, crit_gw, istart, iend)
        type(criteria_riverflow), intent(out) :: crit_river(:)
        type(criteria_groundwater), intent(out) :: crit_gw(:)
        integer, intent(in), optional :: istart
        integer, intent(in), optional :: iend

        integer :: jstart, jend
        type(Input) :: sqrt_riverobs
        type(Output) :: sqrt_riverflow

        jstart = 1
        if (present(istart)) jstart = istart

        if (allocated(riverobs%data)) then
            jend = size(riverobs%data, dim=1)
            if (present(iend)) jend = iend
            crit_river(:)%nash = nash( &
                riverobs%data(jstart:jend, :), &
                riverflow%data(jstart:jend, :), &
                -2 &
            )
            crit_river(:)%kge = kge( &
                riverobs%data(jstart:jend, :), &
                riverflow%data(jstart:jend, :), &
                -2 &
            )
            crit_river(:)%kge_2012 = kge_2012( &
                riverobs%data(jstart:jend, :), &
                riverflow%data(jstart:jend, :), &
                -2 &
            )
            crit_river(:)%ratio = ratio( &
                riverobs%data(jstart:jend, :), &
                riverflow%data(jstart:jend, :), &
                -2 &
            )
            sqrt_riverobs = riverobs
            call sqrt_riverobs%transform("square root")
            sqrt_riverflow = riverflow
            call sqrt_riverflow%transform("square root")
            crit_river(:)%nash_sqrt = nash( &
                sqrt_riverobs%data(jstart:jend, :), &
                sqrt_riverflow%data(jstart:jend, :), &
                -2 &
            )
            crit_river(:)%kge_sqrt = kge( &
                sqrt_riverobs%data(jstart:jend, :), &
                sqrt_riverflow%data(jstart:jend, :), &
                -2 &
            )
            crit_river(:)%kge_2012_sqrt = kge_2012( &
                sqrt_riverobs%data(jstart:jend, :), &
                sqrt_riverflow%data(jstart:jend, :), &
                -2 &
            )
        else
            crit_river(:)%nash = 1e+20
            crit_river(:)%kge = 1e+20
            crit_river(:)%kge_2012 = 1e+20
        endif

        if (allocated(groundwaterobs%data)) then
            jend = size(groundwaterobs%data, dim=1)
            if (present(iend)) jend = iend
            crit_gw(:)%nash = nash( &
                groundwaterobs%data(jstart:jend, :), &
                watertable%data(jstart:jend, :), &
                9999 &
            )
        else
            crit_gw(:)%nash = 1e+20
        endif
    end subroutine compute_criteria
end module
