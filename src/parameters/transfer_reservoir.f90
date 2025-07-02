! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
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
        real :: h = 0.
        real :: h_max = 0.
    contains
        procedure :: transf
    end type

contains

    subroutine transf(self, total_runoff, runoff, seepage, overfl)
        class(transfer_reservoir), intent(inout) :: self
        real, intent(in) :: total_runoff
        real, intent(out) :: runoff
        real, intent(out) :: seepage
        real, intent(out) :: overfl

        real :: h0

        h0 = self%h + total_runoff
        overfl = 0.

        associate ( &
            t => self%halflife%value, &
            r => self%runoffseepage%value, &
            ot => self%overflow%threshold%value, &
            rt => self%overflow%halflife%value &
        )

        if (ot > 0.) then
            if (h0 > ot) then
                overfl = (h0 - ot) / rt
                h0 = max(h0 - overfl, 0.)
            endif
        endif

        ! If t = 1, the whole flows = seepage
        self%h = h0 * (t - 1) / (t  + h0 / r)
        if (t > 1.0) then
            seepage = r * log(1 + h0 / (r * t))
        else
            seepage = total_runoff
        endif
        runoff = max(h0 - self%h - seepage, 0.)
        seepage = (h0 - self%h) - runoff

        if (self%h_max < self%h) then
            self%h_max = self%h
        endif

        end associate
    end subroutine
end module mod_transfer_reservoir