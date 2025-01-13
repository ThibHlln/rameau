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
module mod_arrays_all
    use mod_watershed
    use mod_tree

    implicit none

    type :: real_wrap_field
        real, allocatable :: field(:)
    end type

    type :: int_wrap_field
        integer, allocatable :: field(:)
    end type


    interface create_arrays
        module procedure :: create_arrays_real
        module procedure :: create_arrays_integer
    end interface

contains

    subroutine create_arrays_real(nwatershed, fields, field_out)
        integer, intent(in) :: nwatershed
        type(real_wrap_field), intent(in) :: fields(:)
        real, allocatable, intent(out) :: field_out(:)

        integer :: i

        integer, allocatable :: arr_sizes(:)
        real, allocatable :: values2(:, :)
        real, allocatable :: values3(:, :)

        allocate(arr_sizes(nwatershed))

        arr_sizes(:) = 0
        do i = 1, nwatershed
            if (allocated(fields(i)%field)) then
                arr_sizes(i) = size(fields(i)%field)
            endif
        enddo
        if ((arr_sizes(1) /= 0.0) .and. (all(arr_sizes(:) == arr_sizes(1)))) then
            ! Enter condition means all fields are allocated 
            ! since arr_sizes(:) /= 0.0
            allocate(values2(nwatershed, arr_sizes(1)))
            allocate(values3(nwatershed, arr_sizes(1)))
            values2(:, :) = 0.0
            values3(:, :) = 0.0
            do i = 1, nwatershed
                values2(i, :) = fields(1)%field(:)
                values3(i, :) = fields(i)%field(:)
            enddo
            if (all(values2 == values3)) then
                ! Same list for all watersheds
                allocate(field_out(arr_sizes(1)))
                field_out = values2(1, :)
            endif
            deallocate(values2)
            deallocate(values3)
        endif
    end subroutine

    subroutine create_arrays_integer(nwatershed, fields, field_out)
        integer, intent(in) :: nwatershed
        type(int_wrap_field), intent(in) :: fields(:)
        integer, allocatable, intent(out) :: field_out(:)

        integer :: i

        integer, allocatable :: arr_sizes(:)
        integer, allocatable :: values2(:, :)
        integer, allocatable :: values3(:, :)

        allocate(arr_sizes(nwatershed))

        arr_sizes(:) = 0
        do i = 1, nwatershed
            if (allocated(fields(i)%field)) then
                arr_sizes(i) = size(fields(i)%field)
            endif
        enddo
        if ((arr_sizes(1) /= 0.0) .and. (all(arr_sizes(:) == arr_sizes(1)))) then
            ! Enter condition means all fields are allocated 
            ! since arr_sizes(:) /= 0.0
            allocate(values2(nwatershed, arr_sizes(1)))
            allocate(values3(nwatershed, arr_sizes(1)))
            values2(:, :) = 0.0
            values3(:, :) = 0.0
            do i = 1, nwatershed
                values2(i, :) = fields(1)%field(:)
                values3(i, :) = fields(i)%field(:)
            enddo
            if (all(values2 == values3)) then
                ! Same list for all watersheds
                allocate(field_out(arr_sizes(1)))
                field_out = values2(1, :)
            endif
            deallocate(values2)
            deallocate(values3)
        endif
    end subroutine
end module