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
module mod_pumping_reservoir
    use mod_halflife
    use mod_parameter

    implicit none

    type :: pumping_reservoir
        type(halflife) :: halflife_rise = halflife( &
            time = parameter( &
                value=0, opti=.false., lower=0.05, upper=10, sameas=0 &
            ) &
        )
        type(halflife) :: halflife_fall = halflife( &
            time = parameter( &
                value=0, opti=.false., lower=0.05, upper=15, sameas=0 &
            ) &
        )
        type(parameter) :: coefficient = parameter( &
            value=1, opti=.false., bounds=.false. &
        )
        real :: h = 0
        real :: gm = 0
    contains
        procedure :: set_states_to_zeros
        procedure :: pumping_budget
    end type

contains

    subroutine set_states_to_zeros(self)
        class(pumping_reservoir), intent(inout) :: self

        self%h = 0.0
        self%gm = 0.0
    end subroutine

    subroutine pumping_budget(self, qpumping, qg)
        class(pumping_reservoir), intent(inout) :: self
        real, intent(in) :: qpumping
        real, intent(out) :: qg

        real :: alimg

        self%h = self%h + qpumping
        alimg = self%h / self%halflife_rise%value
        self%h = self%h - alimg
        if (abs(self%h) < 1.e-20) self%h = 0.
        
        self%gm = self%gm + alimg
        qg = self%gm / self%halflife_fall%value
        self%gm = self%gm - qg
        if (abs(self%gm) < 1.e-20) self%gm = 0.
    end subroutine pumping_budget

end module mod_pumping_reservoir