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

module states_collection_wrapper
    use iso_c_binding

    use tomlf_error, only : toml_error

    use mod_parameter
    use mod_states_collection
    use mod_utils_strings

    implicit none
  
    public

contains

    subroutine states_collection_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(states_collection), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine states_collection_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(states_collection), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine states_collection_get_states_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        integer :: ds(1)
        type(states_collection), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%states)) then
            ds = size(var%states)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine states_collection_get_states(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), target, intent(out) :: ptr1(d)

        integer :: i
        type(states_collection), pointer :: var
        type(states), pointer :: var1(:)

        call c_f_pointer(ptr, var)
        if (allocated(var%states)) then
            var1(1:d) => var%states(:)
            do i=1, d
                ptr1(i) = c_loc(var1(i))
            enddo
        endif
    end subroutine

    subroutine states_collection_set_states(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(1:d)

        integer :: i
        type(states_collection), pointer :: var
        type(states), pointer :: var2

        call c_f_pointer(ptr, var)
        if (allocated(var%states)) deallocate(var%states)
        allocate(var%states(d))
        do i=1, d
            call c_f_pointer(ptr1(i), var2)
            var%states(i) = var2
        enddo
    end subroutine

    subroutine states_collection_from_file(ptr, path, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: path(len1 + 1)

        type(states_collection), pointer :: var
        character(len=len1) :: var1

        call c_f_pointer(ptr, var)
        call copy_string_ctof(path, var1)
        call var%from_file(var1, var%error)
    end subroutine

    subroutine states_collection_to_file(ptr, path, len1, ids, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: path(len1 + 1)
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: ids(d)

        type(states_collection), pointer :: var
        character(len=len1) :: var1

        call c_f_pointer(ptr, var)
        call copy_string_ctof(path, var1)
        call var%to_file(var1, ids)
    end subroutine

    subroutine states_collection_get_error(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(states_collection), pointer :: var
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