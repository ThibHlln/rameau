module mod_gw_halflife
    use mod_parameter
    use mod_halflife

    type, extends(halflife) :: gw_halflife
        type(parameter) :: tdrain = parameter( &
            value=0, opti=.false., sameas=0, lower=0.05, upper=50 &
        )
        type(parameter) :: tbaseflow = parameter( &
            value=0, opti=.false., sameas=0, lower=0.05, upper=15 &
        )
    contains
        procedure :: init => init_gw_halflife
        procedure :: init_gw_halflife
    end type gw_halflife

contains

    subroutine init_gw_halflife(self, deltat, unit)
        class(gw_halflife), intent(inout) :: self
        type(timedelta), intent(in) :: deltat(:)
        character(len=*), optional, intent(in) :: unit

        if ((self%tdrain%value > 0) .and. (self%tbaseflow%value) > 0.) then
            self%time%value = self%tdrain%value * self%tbaseflow%value / (self%tdrain%value + self%tbaseflow%value)
        else if (self%tdrain%value > 0.) then
            self%time%value = self%tdrain%value
        else
            self%time%value = self%tbaseflow%value
        endif

        call self%init_halflife(deltat, unit)
    end subroutine init_gw_halflife
end module mod_gw_halflife