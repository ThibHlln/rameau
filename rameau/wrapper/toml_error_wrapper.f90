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
module wrapper_toml_error
    use iso_c_binding
    use tomlf_error, only : toml_error
    use mod_utils_strings

contains

    subroutine toml_error_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(toml_error), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine toml_error_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(toml_error), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine toml_error_set_stat(ptr, val) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(toml_error), pointer :: my
        integer(c_int), intent(in) :: val
        call c_f_pointer(ptr, my)
        my%stat = val
    end subroutine

    subroutine toml_error_get_stat(ptr, val) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(toml_error), pointer :: my
        integer(c_int), intent(out) :: val
        call c_f_pointer(ptr, my)
        val = my%stat
    end subroutine

    subroutine toml_error_get_message(ptr, str2_copy, str2_len) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: str2_len
        character(kind=c_char), intent(out) :: str2_copy(str2_len + 1)
        type(toml_error), pointer :: my
        call c_f_pointer(ptr, my)
        if (allocated(my%message)) then
            call copy_string_ftoc(my%message, str2_copy)
        endif
    end subroutine
  
    subroutine toml_error_get_message_size(ptr, str2_len) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: str2_len
        type(toml_error), pointer :: my
        call c_f_pointer(ptr, my)
        str2_len = len(my%message)
    end subroutine
  
    subroutine toml_error_set_message(ptr, new_str2, str2_len) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: str2_len
        character(kind=c_char), intent(in) :: new_str2(str2_len+1)
        type(toml_error), pointer :: my
        call c_f_pointer(ptr, my)
        if (allocated(my%message)) deallocate(my%message)
        allocate(character(str2_len) :: my%message)
        call copy_string_ctof(new_str2, my%message)
    end subroutine

end module