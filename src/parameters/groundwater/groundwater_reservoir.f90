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
module mod_groundwater_reservoir
    use mod_parameter
    use mod_gw_halflife
    use mod_storage
    use mod_overflow

    implicit none

    type :: groundwater_reservoir
        type(gw_halflife) :: halflife 
        type(parameter) :: exchanges = parameter( &
            value=0, opti=.false., sameas=0, lower=-20., upper=20. &
        )
        type(overflow) :: overflow = overflow ( &
            threshold = parameter( &
                value=0, lower=0, upper=9999, opti=.false., sameas=0 &
            ) &
        )
        real :: h = 0.
        real :: h_max = 0.
    contains
        procedure :: drain
        procedure :: get_baseflow
        procedure :: get_drainage
        procedure :: ext_drain
    end type groundwater_reservoir

contains

    subroutine drain(self, seepage, flow, overfl, gw_state, unmet_pump)
        class(groundwater_reservoir), intent(inout) :: self
        real, intent(in) :: seepage
        real, intent(out) :: flow
        real, intent(out) :: overfl
        real, intent(out) :: gw_state
        real, intent(out) :: unmet_pump

        real :: h0

        associate (ot => self%overflow%threshold%value, &
            rt => self%overflow%halflife%value)

        h0 = self%h + seepage
        unmet_pump = abs(min(0.0, h0))
        h0 = max(0.0, h0)
        overfl = 0.

        flow = min(h0 / self%halflife%value, h0)
        self%h = h0 - flow

        if (ot > 0.) then
            if (self%h > ot) then
                overfl = (self%h - ot) / rt
                self%h = max(self%h - overfl, 0.)
            endif
        endif

        gw_state = self%h

        if (self%h > self%h_max) then
            self%h_max = self%h
        endif

        end associate
    end subroutine drain

    subroutine get_baseflow(self, flow, baseflow)
        class(groundwater_reservoir), intent(inout) :: self
        real, intent(in) :: flow
        real, intent(out) :: baseflow

        if ((self%halflife%tdrain%value > 0) .and. (self%halflife%tbaseflow%value) > 0.) then
            baseflow = self%halflife%time%value / self%halflife%tbaseflow%value * flow
        else if (self%halflife%tbaseflow%value > 0.) then
            baseflow = flow
        else
            baseflow = 0.0
        endif
    end subroutine get_baseflow

    subroutine get_drainage(self, flow, drainage)
        class(groundwater_reservoir), intent(inout) :: self
        real, intent(in) :: flow
        real, intent(out) :: drainage

        if ((self%halflife%tdrain%value > 0) .and. (self%halflife%tbaseflow%value) > 0.) then
            drainage = self%halflife%time%value / self%halflife%tdrain%value * flow
        else if (self%halflife%tdrain%value > 0) then
            drainage = flow
        else
            drainage = 0.0
        endif
    end subroutine get_drainage

    subroutine ext_drain(self, baseflow, exchange_flow)
        class(groundwater_reservoir), intent(inout) :: self
        real, intent(in) :: baseflow
        real, intent(out) :: exchange_flow

        exchange_flow = 0.
        if (self%exchanges%value /= 0.) then
            exchange_flow = max(self%exchanges%value / 100. * baseflow, -baseflow)
        endif
    end subroutine ext_drain
end module mod_groundwater_reservoir