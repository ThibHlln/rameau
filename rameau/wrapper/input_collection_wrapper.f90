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

module wrapper_input_collection
    use iso_c_binding
    use datetime_module
    use mod_input_collection, only : input_collection
    use mod_input, only : input
    use mod_input_format
    use tomlf_error, only : toml_error
    use mod_files
    use mod_tree

    implicit none
  
    public

    private :: get_process, set_process

contains
  
    subroutine input_collection_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(input_collection), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine input_collection_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_collection), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine input_collection_get_input(ptr, ptr1, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1
        integer(c_int), intent(in) :: id

        type(input_collection), pointer :: val

        call c_f_pointer(ptr, val)
        select case(id)
        case(0)
            call get_process(val%rainfall, ptr1)
        case(1)
            call get_process(val%pet, ptr1)
        case(2)
            call get_process(val%temperature, ptr1)
        case(3)
            call get_process(val%snow, ptr1)
        case(4)
            ptr1 = c_loc(val%riverobs)
        case(5)
            ptr1 = c_loc(val%groundwaterobs)
        case(6)
            ptr1 = c_loc(val%riverpumping)
        case(7)
            ptr1 = c_loc(val%groundwaterpumping)
        end select
    end subroutine

    subroutine input_collection_set_input(ptr, ptr1, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1
        integer(c_int), intent(in) :: id

        type(input_collection), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)

        call c_f_pointer(ptr, val)
        select case(id)
        case(0)
            call set_process(val%rainfall, val1)
        case(1)
            call set_process(val%pet, val1)
        case(2)
            call set_process(val%temperature, val1)
        case(3)
            call set_process(val%snow, val1)
        case(4)
            val%riverobs = val1
        case(5)
            val%groundwaterobs = val1
        case(6)
            val%riverpumping = val1
        case(7)
            val%groundwaterpumping = val1
        end select
    end subroutine

    subroutine input_collection_get_input_format(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_collection), pointer :: val

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%fmt)
    end subroutine

    subroutine input_collection_set_input_format(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_collection), pointer :: val
        type(input_format), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        val%fmt = val1
    end subroutine

    subroutine get_process(val, ptr1)
        class(input), allocatable, target, intent(inout) :: val
        type(c_ptr), intent(out) :: ptr1

        type(input), pointer :: val1

        if (.not. allocated(val)) allocate(input::val)
        val1 => val
        ptr1 = c_loc(val1)
    end subroutine

    subroutine set_process(val, val1)
        class(input), allocatable, intent(inout) :: val
        type(input), intent(in) :: val1

        if (allocated(val)) deallocate(val)
        allocate(input::val)

        select type(q => val)
        type is (input)
            q = val1
        end select
    end subroutine

    subroutine input_collection_set_filenames(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_collection), pointer :: var
        type(files), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%filenames = var1
    end subroutine

    subroutine input_collection_get_filenames(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_collection), pointer :: var
        type(files), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%filenames
        ptr1 = c_loc(var1)
    end subroutine

    subroutine input_collection_read_data_from_files(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_collection), pointer :: val

        call c_f_pointer(ptr, val)

        call val%allocate_all_meteo_inputs()

        call val%read_meteo_from_files(val%filenames, val%error)
        if (allocated(val%error)) return
        call val%read_observation_from_files(val%filenames, val%error)
        if (allocated(val%error)) return
    end subroutine

    subroutine input_collection_get_error(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_collection), pointer :: var
        type(toml_error), pointer :: var1

        call c_f_pointer(ptr, var)
        if (.not. allocated(var%error)) then
            allocate(var%error)
            var%error%stat = 0.0
        endif
        var1 => var%error
        ptr1 = c_loc(var1)
    end subroutine

end module