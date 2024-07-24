module mod_delay_flow
    use mod_parameter

    implicit none

    type :: delay_flow
        type(parameter) :: time
        integer :: ifloor = 0
        integer :: iceiling = 0
        real :: xrest = 0
    contains
        procedure :: init => init_delay_flow
        procedure :: delayed_flow
    end type

contains

    subroutine init_delay_flow(self)
        class(delay_flow), intent(inout) :: self

        self%time%value = max(self%time%value, 0.0)
        self%ifloor = floor(self%time%value)
        self%iceiling = ceiling(self%time%value)
        self%xrest = self%time%value - self%ifloor
    end subroutine 
    
    real function delayed_flow(self, flow, current_step, n)
        class(delay_flow), intent(inout) :: self
        integer, intent(in) :: n
        real, intent(in) :: flow(-n:)
        integer, intent(in) :: current_step

        if (self%time%value > 0) then
            if (current_step - self%ifloor > 0) then
                delayed_flow =  self%xrest * flow(current_step - self%ifloor)
                if (current_step - self%iceiling > 0) then
                    delayed_flow = delayed_flow + (1 - self%xrest) * flow(current_step - self%iceiling)
                endif
            else
                delayed_flow = 0.0
            endif
        else
            delayed_flow = flow(current_step)
        endif
    end function
end module mod_delay_flow