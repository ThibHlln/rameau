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
module mod_my_date
    use datetime_module
    use stdlib_kinds, only: i8 => int64, i4 => int32, dp

    implicit none

    integer(i8), private :: ii

    real(dp), parameter :: zero = 0._dp, one = 1._dp

  ! Constant multipliers to transform a number of some time unit to another
    real(dp), parameter :: d2h = 24._dp ! day -> hour
    real(dp), parameter :: h2d = one / d2h ! hour -> day
    real(dp), parameter :: d2m = d2h * 60._dp ! day -> minute
    real(dp), parameter :: m2d = one / d2m ! minute -> day
    real(dp), parameter :: m2h = one / 60 ! minute -> hour
    real(dp), parameter :: s2d = m2d / 60 ! second -> day
    real(dp), parameter :: d2s = 86400._dp ! day -> second
    real(dp), parameter :: h2s = 3600._dp ! hour -> second
    real(dp), parameter :: s2h = one / h2s ! second -> hour
    real(dp), parameter :: m2s = 60._dp ! minute -> second
    real(dp), parameter :: s2m = one / m2s ! second -> minute

    type :: my_date
        type(datetime) :: date
        integer(i8) :: date_sec
    contains
        procedure :: init => init_from_date
        procedure :: init_from_sec => init_from_sec_date
    end type

contains

    subroutine init_from_date(self, date)
        class(my_date), intent(inout) :: self
        type(datetime), intent(in) :: date
        type(timedelta) :: dt

        self%date = date
        if (date /= datetime(9999, 12, 31)) then
            dt = self%date - datetime(1970, 1, 1)
            self%date_sec = int(dt%total_seconds(), i8)
        else
            self%date_sec = huge(ii)
        endif
    end subroutine

    subroutine init_from_sec_date(self, date_sec)
        class(my_date), intent(inout) :: self
        integer(i8), intent(in) :: date_sec

        real(dp) :: days
        real(dp) :: hours
        real(dp) :: minutes
        real(dp) :: seconds
        integer :: idays
        integer :: ihours
        integer :: iminutes
        integer :: iseconds

        self%date_sec = date_sec
        days = date_sec * s2d

        idays = int(days)
        hours = (days - idays) * d2h
        ihours = int(hours)
        minutes = (hours - ihours) * m2s
        iminutes = int(minutes)
        seconds = (minutes - iminutes) * m2s
        iseconds = int(seconds)
        self%date = datetime(1970, 1, 1) + timedelta(days=idays, minutes=iminutes, seconds=iseconds)
    end subroutine
end module
