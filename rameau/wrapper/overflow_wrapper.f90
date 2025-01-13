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
module overflow_wrapper
    use iso_c_binding
    use mod_overflow, only : overflow
    use mod_parameter, only : parameter
    use mod_utils_strings

    implicit none
  
    public

contains
  
    subroutine overflow_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(overflow), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine overflow_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine overflow_set_halflife(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(overflow), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife%time = var2
    end subroutine

    subroutine overflow_get_halflife(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife%time)
    end subroutine

    subroutine overflow_set_threshold(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(overflow), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%threshold = var2
    end subroutine

    subroutine overflow_get_threshold(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%threshold)
    end subroutine

    subroutine overflow_set_loss(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: val(20 + 1)

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ctof(val, var%loss)
    end subroutine

    subroutine overflow_get_loss(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(out) :: val(20 + 1)

        type(overflow), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%loss, val)
    end subroutine
end module