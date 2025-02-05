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
module mod_write_value
    use stdlib_kinds, only : i8 => int64
    use mod_parameter
    use tomlf
    use mod_my_date
    use datetime_compat

    implicit none

    private :: define_childs

    integer(i8), private :: ii

    type childsptr
      type(toml_table), pointer :: p
    end type childsptr

    interface write_value
        module procedure :: write_array_real
        module procedure :: write_array_integer
        module procedure :: write_logical
        module procedure :: write_real
        module procedure :: write_integer
        module procedure :: write_char
        module procedure :: write_parameter
        module procedure :: write_datetime
    end interface write_value

contains

    subroutine define_childs(table, label, key, size_key, childs)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        integer, intent(in) :: size_key
        type(childsptr), intent(inout), allocatable :: childs(:)

        integer :: i

        if (allocated(childs)) deallocate(childs)
        allocate(childs(size_key))
        call get_value(table, trim(label), childs(1)%p)
        do i = 1, size_key - 1
            call get_value(childs(i)%p, trim(key(i)), childs(i + 1)%p)
        enddo
        if (size(key) > 1) then
            childs(size_key)%p%implicit = .true.
        endif

    end subroutine 

    subroutine write_parameter(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        type(parameter), intent(in) :: value
        type(parameter), intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)

        character(len=:), allocatable :: yval
        character(len=:), allocatable :: ymin
        character(len=:), allocatable :: ymax
        character(len=:), allocatable :: yopti
        character(len=:), allocatable :: ysameas

        yval = "value"
        ymin = "lower"
        ymax = "upper"
        yopti = "opti"
        ysameas = "sameas"

        if (write_all) then
            if (value%bounds) then
                if ( &
                    all(b%value == value%value) .or. &
                    all(b%lower == value%lower) .or. &
                    all(b%upper == value%upper) .or. &
                    all(b%opti .eqv. value%opti) .or.&
                    all(b%sameas == value%sameas)  &
                ) then
                    call define_childs(table, label, key, size(key) + 1, childs)
                    childs(size(key) + 1)%p%inline = .true.
                endif
                if (all(b%value == value%value)) then
                    call set_value(childs(size(key) + 1)%p, yval, anint(value%value * 1e5)/1e5)
                endif
                if (all(b%lower == value%lower)) then
                    call set_value(childs(size(key) + 1)%p, ymin, anint(value%lower * 1e5)/1e5)
                endif
                if (all(b%upper == value%upper)) then
                    call set_value(childs(size(key) + 1)%p, ymax, anint(value%upper * 1e5)/1e5)
                endif
                if (all(b%opti .eqv. value%opti)) then
                    call set_value(childs(size(key) + 1)%p, yopti, value%opti)
                endif
                if (all(b%sameas == value%sameas)) then
                    call set_value(childs(size(key) + 1)%p, ysameas, int(value%sameas))
                endif
            else
                if ( &
                    all(b%value == value%value) .or. &
                    all(b%opti .eqv. value%opti) &
                ) then
                    call define_childs(table, label, key, size(key) + 1, childs)
                    childs(size(key) + 1)%p%inline = .true.
                endif
                if (all(b%value == value%value)) then
                    call set_value(childs(size(key) + 1)%p, yval, anint(value%value * 1e5)/1e5)
                endif
                if (all(b%opti .eqv. value%opti)) then
                    call set_value(childs(size(key) + 1)%p, yopti, value%opti)
                endif
            endif
        else
            if (value%bounds) then
                if ( &
                    (.not. all(b%value == value%value)) .or. &
                    (.not. all(b%lower == value%lower)) .or. &
                    (.not. all(b%upper == value%upper)) .or. &
                    (.not. all(b%opti .eqv. value%opti)) .or.&
                    (.not. all(b%sameas == value%sameas))  &
                ) then
                    call define_childs(table, label, key, size(key) + 1, childs)
                    childs(size(key) + 1)%p%inline = .true.
                endif
                if (.not. all(b%value == value%value)) then
                    call set_value(childs(size(key) + 1)%p, yval, anint(value%value * 1e5)/1e5)
                endif
                if (.not. all(b%lower == value%lower)) then
                    call set_value(childs(size(key) + 1)%p, ymin, anint(value%lower* 1e5)/1e5)
                endif
                if (.not. all(b%upper == value%upper)) then
                    call set_value(childs(size(key) + 1)%p, ymax, anint(value%upper * 1e5)/1e5)
                endif
                if (.not. all(b%opti .eqv. value%opti)) then
                    call set_value(childs(size(key) + 1)%p, yopti, value%opti)
                endif
                if (.not. all(b%sameas == value%sameas)) then
                    call set_value(childs(size(key) + 1)%p, ysameas, int(value%sameas))
                endif
            else
                if ( &
                    (.not. all(b%value == value%value)) .or. &
                    (.not. all(b%opti .eqv. value%opti)) &
                ) then
                    call define_childs(table, label, key, size(key) + 1, childs)
                    childs(size(key) + 1)%p%inline = .true.
                endif
                if (.not. all(b%value == value%value)) then
                    call set_value(childs(size(key) + 1)%p, yval, anint(value%value * 1e5)/1e5)
                endif
                if (.not. all(b%opti .eqv. value%opti)) then
                    call set_value(childs(size(key) + 1)%p, yopti, value%opti)
                endif
            endif
        endif
    end subroutine 

    subroutine write_datetime(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        type(my_date), intent(in) :: value
        type(my_date), intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)

        if (value%date_sec /= huge(ii)) then
            if (write_all) then
                if (all(b%date_sec == value%date_sec)) then
                    call define_childs(table, label, key, size(key), childs)
                    call set_value(childs(size(key))%p, trim(key(size(key))), value%date)
                endif
            else
                if (.not. all(b%date_sec == value%date_sec)) then
                    call define_childs(table, label, key, size(key), childs)
                    call set_value(childs(size(key))%p, trim(key(size(key))), value%date)
                endif
            endif
        endif

    end subroutine 

    subroutine write_real(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        real, intent(in) :: value
        real, intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)


        if (write_all) then
            if (all(b == value)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), value)
            endif
        else
            if (.not. all(b == value)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), value)
            endif
        endif
    end subroutine 

    subroutine write_integer(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        integer, intent(in) :: value
        integer, intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)


        if (write_all) then
            if (all(b == value)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), value)
            endif
        else
            if (.not. all(b == value)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), value)
            endif
        endif
    end subroutine 

    subroutine write_logical(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        logical, intent(in) :: value
        logical, intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)

        if (write_all) then
            if (all(b .eqv. value)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), value)
            endif
        else
            if (.not. all(b .eqv. value)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), value)
            endif
        endif
    end subroutine

    subroutine write_char(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        character(len=*), intent(in) :: value
        character(len=*), intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)
        integer :: i(size(b))

        i = index(string=b, substring=value)

        if (write_all) then
            if (all(i == 1)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), trim(value))
            endif
        else
            if (.not. all(i == 1)) then
                call define_childs(table, label, key, size(key), childs)
                call set_value(childs(size(key))%p, trim(key(size(key))), trim(value))
            endif
        endif
    end subroutine 

    subroutine write_array_real(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        real, intent(in) :: value(:)
        real, allocatable, intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)
        type(toml_array), pointer :: array

        if (write_all) then
            if (allocated(b)) then
                call define_childs(table, label, key, size(key), childs)
                call get_value(childs(size(key))%p, trim(key(size(key))), array)
                call set_value(array, value)
            endif
        else
            if (.not. allocated(b)) then
                call define_childs(table, label, key, size(key), childs)
                call get_value(childs(size(key))%p, trim(key(size(key))),  array)
                call set_value(array, value)
            endif
        endif

    end subroutine 

    subroutine write_array_integer(table, label, key, value, b, write_all)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=100), intent(in) :: key(:)
        integer, intent(in) :: value(:)
        integer, allocatable, intent(in) :: b(:)
        logical, intent(in) :: write_all

        type(childsptr), allocatable :: childs(:)
        type(toml_array), pointer :: array

        if (write_all) then
            if (allocated(b)) then
                call define_childs(table, label, key, size(key), childs)
                call get_value(childs(size(key))%p, trim(key(size(key))),  array)
                call set_value(array, value)
            endif
        else
            if (.not. allocated(b)) then
                call define_childs(table, label, key, size(key), childs)
                call get_value(childs(size(key))%p, trim(key(size(key))),  array)
                call set_value(array, value)
            endif
        endif

    end subroutine 
end module mod_write_value