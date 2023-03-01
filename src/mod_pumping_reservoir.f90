module mod_pumping_reservoir
    use mod_halflife

    implicit none

    type :: PumpingReservoir
        type(HalfLife) :: halflife_rise = HalfLife( &
            time = parameter( &
                value=0, opti=0, lower=0, upper=45, sameas=0 &
            ) &
        )
        type(HalfLife) :: halflife_fall = HalfLife( &
            time = parameter( &
                value=0, opti=0, lower=0, upper=45, sameas=0 &
            ) &
        )
        type(parameter) :: coefficient = parameter( &
            value=1, opti=0 &
        )
        real :: h = 0
        real :: gm1 = 0
    contains
        procedure :: pumping_budget
    end type

contains

    subroutine pumping_budget(self, istep, qpumping, qg)
        class(PumpingReservoir), intent(inout) :: self
        integer, intent(in) :: istep
        real, intent(in) :: qpumping
        real, intent(out) :: qg

        real :: alimg

        self%h = self%h + qpumping
        alimg = self%h / self%halflife_rise%value(istep)
        self%h = self%h - alimg
        if (abs(self%h) < 1.e-20) self%h = 0.

        qg  = (self%gm1 + alimg) / self%halflife_fall%value(istep)
        self%gm1 = (self%gm1 + alimg) * (1. - 1. / self%halflife_fall%value(istep))
        if (abs(self%gm1) < 1.e-20) self%gm1 = 0.
    end subroutine pumping_budget

end module mod_pumping_reservoir