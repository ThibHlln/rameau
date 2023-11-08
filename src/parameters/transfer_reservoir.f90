module mod_transfer_reservoir
    use mod_parameter
    use mod_halflife
    use mod_overflow

    implicit none

    type :: transfer_reservoir
        type(parameter) :: runoffseepage = parameter( &
            value=100, opti=.false., sameas=0, lower=1, upper=9999. &
        )
        type(halflife) :: halflife = halflife( &
            time=parameter( &
                value=0.5, opti=.true., sameas=0, lower=0.05, upper=10 &
            ) &
        )
        type(overflow) :: overflow
        real :: h = 0
        real :: h_max
    contains
        procedure :: transf
    end type

contains

    subroutine transf(self, istep, total_runoff, runoff, seepage, overfl)
        class(transfer_reservoir), intent(inout) :: self
        integer, intent(in) :: istep
        real, intent(in) :: total_runoff
        real, intent(out) :: runoff
        real, intent(out) :: seepage
        real, intent(out) :: overfl

        real :: h0

        h0 = self%h + total_runoff
        overfl = 0.

        associate ( &
            t => self%halflife%value(istep), &
            r => self%runoffseepage%value, &
            ot => self%overflow%threshold%value, &
            rt => self%overflow%halflife%value(istep) &
        )

        if (ot > 0.) then
            if (h0 > ot) then
                overfl = (h0 - ot) / rt
                h0 = max(h0 - overfl, 0.)
            endif
        endif

        self%h = h0 * (t - 1) / (t  + h0 / r)
        seepage = r * log(1 + h0 / (r * t))
        runoff = max(h0 - self%h - seepage, 0.)
        seepage = (h0 - self%h) - runoff
        self%h = max(self%h, 0.)

        if (self%h_max < self%h) then
            self%h_max = self%h
        endif

        end associate
    end subroutine
end module mod_transfer_reservoir