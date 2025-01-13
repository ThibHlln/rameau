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
module mod_maxcount
    use stdlib_sorting, only: sort
    use stdlib_kinds, only: i8 => int64

    use mod_parameter

    implicit none
    
    interface maxcount
        module procedure :: real_maxcount
        module procedure :: int_maxcount
        module procedure :: int_8_maxcount
        module procedure :: bool_maxcount
        module procedure :: char_maxcount
        module procedure :: par_maxcount
    end interface maxcount

contains

    real function real_maxcount(x)
        real, intent(in) :: x(:)

        real, allocatable :: values(:)
        real, allocatable :: values2(:)
        integer, allocatable :: pos(:)
        integer :: i, j, icount
        integer :: n

        n = size(x, dim=1)

        allocate(values(n))
        allocate(values2(n))
        allocate(pos(n))

        values(:) = x(:)
        call sort(values)
        values2(:) = x(1)
        pos(:) = 1

        j = 1
        icount = 1
        do i = 2, n
            if (values(i) /= values(i - 1)) then
                values2(j) = values(i -1)
                pos(j) = icount
                j = j + 1
                icount = 0
            endif
            icount = icount + 1
        enddo

        i = maxloc(pos(:), dim=1)
        real_maxcount  = values2(i)
    
    end function real_maxcount

    integer function int_maxcount(x)
        integer, intent(in) :: x(:)

        integer, allocatable :: values(:)
        integer, allocatable :: values2(:)
        integer, allocatable :: pos(:)
        integer :: i, j, icount
        integer :: n

        n = size(x, dim=1)

        allocate(values(n))
        allocate(values2(n))
        allocate(pos(n))

        values(:) = x(:)
        call sort(values)
        values2(:) = x(1)
        pos(:) = 1

        j = 1
        icount = 1
        do i = 2, n
            if (values(i) /= values(i - 1)) then
                values2(j) = values(i -1)
                pos(j) = icount
                j = j + 1
                icount = 0
            endif
            icount = icount + 1
        enddo

        i = maxloc(pos(:), dim=1)
        int_maxcount  = values2(i)
    
    end function int_maxcount

    integer(i8) function int_8_maxcount(x)
        integer(i8), intent(in) :: x(:)

        integer(i8), allocatable :: values(:)
        integer(i8), allocatable :: values2(:)
        integer, allocatable :: pos(:)
        integer :: i, j, icount
        integer :: n

        n = size(x, dim=1)

        allocate(values(n))
        allocate(values2(n))
        allocate(pos(n))

        values(:) = x(:)
        call sort(values)
        values2(:) = x(1)
        pos(:) = 1

        j = 1
        icount = 1
        do i = 2, n
            if (values(i) /= values(i - 1)) then
                values2(j) = values(i -1)
                pos(j) = icount
                j = j + 1
                icount = 0
            endif
            icount = icount + 1
        enddo

        i = maxloc(pos(:), dim=1)
        int_8_maxcount = values2(i)
    end function

    function char_maxcount(x)
        character(len=*), intent(in) :: x(:)

        character(len=len(x)), allocatable :: values(:)
        character(len=len(x)), allocatable :: values2(:)
        character(len=len(x)) :: char_maxcount
        integer, allocatable :: pos(:)
        integer :: i, j, icount
        integer :: n

        n = size(x, dim=1)

        allocate(values(n))
        allocate(values2(n))
        allocate(pos(n))

        values(:) = x(:)
        call sort(values)
        values2(:) = x(1)
        pos(:) = 1

        j = 1
        icount = 1
        do i = 2, n
            if (values(i) /= values(i - 1)) then
                values2(j) = values(i -1)
                pos(j) = icount
                j = j + 1
                icount = 0
            endif
            icount = icount + 1
        enddo


        i = maxloc(pos(:), dim=1)
        char_maxcount  = values2(i)
    
    end function char_maxcount

    logical function bool_maxcount(x)
        logical, intent(in) :: x(:)

        integer :: i
        integer :: n

        n = size(x, dim=1)
        i = count(x, dim=1)

        if (i >= real(n) / 2.) then
            bool_maxcount = .true.
        else
            bool_maxcount = .false.
        endif
    
    end function bool_maxcount

    type(parameter) function par_maxcount(x)
        type(parameter), intent(in) :: x(:)

        real :: val
        real :: min
        real :: max
        logical :: opt
        integer :: sameas

        val = maxcount(x%value)
        opt = maxcount(x%opti)
        min = maxcount(x%lower)
        max = maxcount(x%upper)
        sameas = maxcount(x%sameas)
        par_maxcount = parameter( &
            value=val, opti=opt, lower=min, upper=max, sameas=sameas, &
            bounds=x(1)%bounds &
        )
    end function

end module mod_maxcount