module mod_transfer_reservoir
    use mod_parameter
    use mod_halflife

    implicit none

    type :: transfer_reservoir
        type(parameter) :: runoffseepage = parameter( &
            value=150, opti=0, sameas=0, min=0, max=50 &
        )
        type(halflife) :: halflife = halflife( &
            time=parameter( &
                value=2, opti=0, sameas=0, min=0, max=50 &
            ) &
        )
        real :: h = 0
    contains
        procedure :: transfer
    end type

contains

    subroutine transfer(self, istep, total_runoff, runoff, seepage)
        class(transfer_reservoir), intent(inout) :: self
        integer, intent(in) :: istep
        real, intent(in) :: total_runoff
        real, intent(out) :: runoff
        real, intent(out) :: seepage

        real :: h0

        h0 = self%h + total_runoff

        associate (t => self%halflife%value(istep), r => self%runoffseepage%value)

        self%h = h0 * (t - 1) / (t  + h0 / r)
        seepage = r * log(1 + h0 / (r * t))
        runoff = (h0 - self%h) - seepage
        if (runoff <= 0.) runoff = 0
        seepage = (h0 - self%h) - runoff

        end associate
    end subroutine transfer
end module mod_transfer_reservoir