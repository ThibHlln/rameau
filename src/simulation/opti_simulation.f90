module mod_opti_simulation
    use mod_simulation
    use mod_optimization_options
    use mod_criteria, only : criteria_groundwater, criteria_riverflow

    implicit none

    type, extends(simulation) :: opti_simulation
        type(optimization_options) :: opt
    contains
        procedure :: set_opti_criteria
    end type

contains

    subroutine set_opti_criteria(self, iopti_start, iopti_end)
        class(opti_simulation), intent(inout) :: self
        integer, intent(in) :: iopti_start
        integer, intent(in) :: iopti_end

        call self%compute_criteria( &
            self%outputc%crit_opti_river, self%outputc%crit_opti_gw, &
            iopti_start, iopti_end &
        )
    end subroutine set_opti_criteria

end module mod_opti_simulation