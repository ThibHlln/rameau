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
module mod_edijatno_reservoir
    use mod_parameter
    implicit none
    private
    
    public :: edijatno_reservoir, production_edijatno

    type :: edijatno_reservoir
        type(parameter) :: capacity = parameter(&
            value=150., lower=0, upper=650, opti=.false., sameas=0)
        logical :: pet_decrease = .false.
        real :: sw = 0.0
        real :: sw_max = 0.0
    contains
        procedure :: production => production_edijatno
    end type edijatno_reservoir

    contains

    subroutine production_edijatno(self, rain, pet, runoff, aet, upet)
        class(edijatno_reservoir), intent(inout) :: self
        
        real, intent(in) :: rain
        real, intent(in) :: pet
        real, intent(out) :: runoff
        real, intent(out) :: aet
        real, intent(out) :: upet

        real :: rainr
        real :: petr
        real :: psw
        real :: overflow
        real :: swhc_lim

        runoff = 0.
        aet = 0.
        upet = 0.
        rainr = rain - pet
        rainr = max(rainr, 0.)
        petr = pet - rain
        petr = max(petr, 0.)
        if (abs(rain - pet) < 1e-6) then
            aet = pet
        else if (petr > 0) then
            psw = self%sw
            if (.not. self%pet_decrease) then
                self%sw = psw * (1. - tanh(petr/self%capacity%value)) &
                        / (1. + (1. - self%sw/self%capacity%value) * tanh(petr/self%capacity%value))
            else
                swhc_lim = 0.5 * self%capacity%value
                if (psw > swhc_lim) then
                    ! No limitations and nominal PET
                    self%sw = psw - petr
                else
                    ! Identical law applied with swhc_lim
                    self%sw = psw * (1. - tanh(petr/swhc_lim)) &
                             / (1. + (1. - psw/swhc_lim) * tanh(petr/swhc_lim))
                end if
            end if
            self%sw = max(0., self%sw)
            aet = rain + psw - self%sw
            upet = pet - aet
        else if (rainr > 0.) then
            aet = pet
            psw = self%sw
            self%sw = (psw + self%capacity%value * tanh(rainr / self%capacity%value))  &
                / (1 + psw / self%capacity%value * tanh(rainr / self%capacity%value))
            overflow  = max(self%sw - self%capacity%value , 0.)
            ! Following test actually useless
            ! since even if  rainr = +inifity, sw = swhc
            self%sw = min(self%sw , self%capacity%value)
            runoff = rainr - (self%sw - psw) + overflow
        endif
    
        if (self%sw_max < self%sw) then
            self%sw_max = self%sw
        endif
    end subroutine production_edijatno

end module mod_edijatno_reservoir