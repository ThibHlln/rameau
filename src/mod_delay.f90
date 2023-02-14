module mod_delay
    use mod_parameter
    implicit none

    type :: DelayFlow
        type(parameter) :: time = parameter( &
            value=0, opti=0, lower=0, upper=45, sameas=0 &
        )

        integer, private :: ifloor
        integer, private :: iceiling
        real, private :: xrest

    contains
        procedure :: initialize
        procedure :: delayed_flow
    end type

contains

    subroutine initialize(self)
        class(DelayFlow), intent(inout) :: self
        self%ifloor = floor(self%time%value)
        self%iceiling = ceiling(self%time%value)
        self%xrest = self%time%value - self%ifloor

    end subroutine
    
    real function delayed_flow(self, flow, current_step)
        class(DelayFlow), intent(inout) :: self
        real :: flow(*)
        integer :: current_step

        if (self%time%value > 0) then
            if (current_step - self%ifloor > 0) then
                delayed_flow = &
                    self%xrest * flow(current_step - self%ifloor) + &
                    (1 - self%xrest) * flow(current_step - self%iceiling)
            else
                delayed_flow = 0.0
            endif
        else
            delayed_flow = flow(current_step)
        endif
    end function delayed_flow

end module mod_delay