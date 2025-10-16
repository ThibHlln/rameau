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
!> Definition of configuration data with serde properties.
!> Each data record knows how to serialize and deserialize itself.
module serde_class
    use tomlf, only : toml_table, toml_load, toml_serializer, &
        toml_context, toml_key, toml_dump
    use tomlf_error, only : toml_error, make_error
    use mod_keywords

    implicit none
    private

    public :: serde_record

    type, abstract :: serde_record
        type(keywords) :: kw
    contains
        generic :: load => load_from_file, load_from_unit, load_from_toml
        procedure :: load_from_file
        procedure, private :: load_from_unit
        procedure, private :: browse_table
        procedure :: check_table
        procedure(load_from_toml), deferred :: load_from_toml
        generic :: dump => dump_to_file, dump_to_unit, dump_to_toml
        procedure, private :: dump_to_file
        procedure, private :: dump_to_unit
        procedure(dump_to_toml), deferred :: dump_to_toml
    end type serde_record

    abstract interface
        subroutine load_from_toml(self, table, context, error)
            import :: serde_record, toml_table, toml_context, toml_error
            class(serde_record), intent(inout) :: self
            type(toml_table), intent(inout) :: table
            type(toml_context), intent(out) :: context
            type(toml_error), allocatable, intent(out) :: error
        end subroutine load_from_toml
        subroutine dump_to_toml(self, table, error)
            import :: serde_record, toml_table, toml_error
            class(serde_record), intent(inout) :: self
            type(toml_table), intent(inout) :: table
            type(toml_error), allocatable, intent(out) :: error
        end subroutine dump_to_toml
    end interface

contains

    subroutine load_from_file(self, file, context, error)
        class(serde_record), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error

        type(toml_error), allocatable :: parse_error
        type(toml_table), allocatable :: table

        call toml_load(table, file, error=parse_error)

        if (allocated(parse_error)) then
            allocate(error)
            call make_error(error, parse_error%message)
            return
        end if

        call self%load(table, context, error)
        if (allocated(error)) return
    end subroutine load_from_file

    subroutine check_table(self, file, error)
        class(serde_record), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(toml_error), allocatable, intent(out) :: error

        type(toml_error), allocatable :: parse_error
        type(toml_table), allocatable :: table

        call toml_load(table, file, error=parse_error)

        if (allocated(parse_error)) then
            allocate(error)
            call make_error(error, parse_error%message)
            return
        end if

        call self%browse_table(table, error)
        if (allocated(error)) return
    end subroutine

    recursive subroutine browse_table(self, table, error)
        class(serde_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(toml_error), allocatable, intent(out) :: error

        type(toml_key), allocatable :: list(:)
        type(toml_table), pointer :: child
        integer :: ikey

        character(len=200) :: my_key
        integer :: res1, res2
        integer :: stat

        res1 = 0
        res2 = 0

        call table%get_keys(list)

        do ikey = 1, size(list)
            call get_value(table, list(ikey), child)
            if (associated(child)) then
                call self%browse_table(child, error)
                if (allocated(error)) return
            endif
            my_key = list(ikey)%key
            ! Find in character keys
            res1 = findloc(self%kw%keys, my_key, dim=1)
            if (res1 == 0) then
                if (trim(my_key) == "minimum_riverflow") then
                    print*, "Warning: '"//trim(my_key)//"' is depecrated keyword. "// &
                            "Use '"//self%kw%yminimum//"' instead."
                    cycle
                endif
                ! Find in integer key of watersheds
                read(my_key, *, iostat=stat) res2
                if (stat /= 0) then
                    call make_error(error, "Unknown key "//list(ikey)%key)
                    return
                endif
            endif
        enddo
    end subroutine

    subroutine load_from_unit(self, unit, context, error)
        class(serde_record), intent(inout) :: self
        integer, intent(in) :: unit
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error

        type(toml_error), allocatable :: parse_error
        type(toml_table), allocatable :: table

        call toml_load(table, unit, error=parse_error)

        if (allocated(parse_error)) then
            allocate(error)
            call move_alloc(parse_error%message, error%message)
            return
        end if

        call self%load(table, context, error)
        if (allocated(error)) return
    end subroutine load_from_unit

    subroutine dump_to_file(self, file, error)
        class(serde_record), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(toml_error), allocatable, intent(out) :: error

        integer :: unit

        open(file=file, newunit=unit)
        call self%dump(unit, error)
        close(unit)
    end subroutine dump_to_file

    subroutine dump_to_unit(self, unit, error)
        class(serde_record), intent(inout) :: self
        integer, intent(in) :: unit
        type(toml_error), allocatable, intent(out) :: error

        type(toml_table) :: table

        table = toml_table()

        call self%dump(table, error)

        if (.not. allocated(error)) then
            call toml_dump(table, unit, error)
        endif
    end subroutine dump_to_unit

end module serde_class