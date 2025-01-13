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
module mod_thornthwaite_reservoir
    !! Production function using the Thornthwaite equation (Thornthwaite, 1948)
    use mod_parameter
    implicit none
    private

    public :: thornthwaite_reservoir, production_thornthwaite

    type :: thornthwaite_reservoir
        type(parameter) :: capacity = parameter(&
            value=0, lower=0, upper=500., opti=.false., sameas=0)
        real :: sw = 0
        real :: sw_max = 0.0
    contains
        procedure :: production => production_thornthwaite
    end type thornthwaite_reservoir

    contains

    subroutine production_thornthwaite(self, rain, pet, runoff, aet, upet)
        class(thornthwaite_reservoir), intent(inout) :: self
        real, intent(in) :: rain
        real, intent(in) :: pet
        real, intent(out) :: runoff
        real, intent(out) :: aet
        real, intent(out) :: upet

        upet = 0.

        if (pet <= rain) then
            aet = pet
            self%sw = self%sw + (rain - pet)
            if (self%sw > self%capacity%value) then
                runoff = self%sw - self%capacity%value
                self%sw = self%capacity%value
            else
                runoff = 0
            endif
        else
            aet = min(rain + self%sw, pet)
            self%sw = max(0., self%sw - (pet - rain))
            upet = max(0., pet - aet)
            runoff = 0
        endif

        if (self%sw_max < self%sw) then
            self%sw_max = self%sw
        endif

    end subroutine production_thornthwaite

end module mod_thornthwaite_reservoir