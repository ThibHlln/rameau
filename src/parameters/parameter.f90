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
module mod_parameter

    implicit none

    type :: parameter
        real :: value = 0.
        real :: lower = 0.
        real :: upper = 0.
        logical :: opti = .false.
        integer :: sameas = 0
        logical :: bounds = .true. ! Used only for writing to toml
    end type parameter

    interface operator(==)
        module procedure :: equal
    end interface operator(==)

    interface operator(*)
        module procedure :: parameter_mul_real
        module procedure :: parameter_mul_parameter
    end interface operator(*)
contains

    type(parameter) function parameter_mul_real(t1, const) result(res)
        type(parameter), intent(in) :: t1
        real, intent(in) :: const

        res%value = t1%value * const
        res%lower = t1%lower * const
        res%upper = t1%upper * const
        res%opti = t1%opti
        res%sameas = t1%sameas
        res%bounds = t1%bounds
    end function

    type(parameter) function parameter_mul_parameter(t1, t2) result(res)
        class(parameter), intent(in) :: t1
        class(parameter), intent(in) :: t2

        res%value = t1%value * t2%value
        res%lower = t1%lower * t2%lower
        res%upper = t1%upper * t2%upper
        res%opti = t1%opti
        res%sameas = t1%sameas
        res%bounds = t1%bounds
    end function

    logical function equal(t1, t2) result(pos)
        type(parameter), intent(in) :: t1, t2

        pos = .false.
        if ( &
            (t1%value == t2%value) .and. &
            (t1%lower == t2%lower) .and. &
            (t1%upper == t2%upper) .and. &
            (t1%opti .eqv. t2%opti) .and. &
            (t1%sameas == t2%sameas)  &
        ) then
            pos = .true.
        endif
    end function

end module mod_parameter