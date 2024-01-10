module mod_opti_simulation
    use mod_simulation
    use mod_optimization_settings
    use mod_metrics, only : metrics_groundwater, metrics_riverflow

    implicit none

    type, extends(simulation) :: opti_simulation
        type(optimization_settings) :: opt
    contains
        procedure :: set_opti_metrics
    end type

contains

    subroutine set_opti_metrics(self, iopti_start, iopti_end)
        class(opti_simulation), intent(inout) :: self
        integer, intent(in) :: iopti_start
        integer, intent(in) :: iopti_end

        call self%compute_metrics( &
            self%outputc%metrics_opti_river, self%outputc%metrics_opti_gw, &
            iopti_start, iopti_end &
        )
    end subroutine set_opti_metrics

end module mod_opti_simulation