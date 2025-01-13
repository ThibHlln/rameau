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
module wrapper_datetime
    use iso_c_binding
    use datetime_module
    use, intrinsic :: iso_fortran_env, only: real64

    implicit none

contains

    subroutine datetime_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(datetime), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine datetime_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(datetime), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine datetime_get_datetime( &
        ptr, year, month, day, hour, minute, second, millisecond) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: year, month, day, hour, minute, second, millisecond

        type(datetime), pointer :: date

        call c_f_pointer(ptr, date)

        year = date%getYear()
        month = date%getMonth()
        day = date%getDay()
        hour = date%getHour()
        minute = date%getMinute()
        second = date%getSecond()
        millisecond = date%getMillisecond()
    end subroutine

    subroutine datetime_set_datetime( &
        ptr, year, month, day, hour, minute, second, millisecond) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in), optional :: year, month, day, hour, minute, second, millisecond

        type(datetime), pointer :: date
        integer :: tyear = 1
        integer :: tmonth = 1
        integer :: tday = 1
        integer :: thour = 0
        integer :: tminute = 0
        integer :: tsecond = 0
        integer :: tmillisecond = 0

        call c_f_pointer(ptr, date)

        if (present(year)) tyear = year
        if (present(month)) tmonth = month
        if (present(day)) tday = day
        if (present(hour)) thour = hour
        if (present(minute)) tminute = minute
        if (present(second)) tsecond = second
        if (present(millisecond)) tmillisecond = millisecond

        date = datetime(year=tyear, month=tmonth, day=tday, &
            minute=tminute, second=tsecond, &
            millisecond=tmillisecond)
    end subroutine

end module wrapper_datetime