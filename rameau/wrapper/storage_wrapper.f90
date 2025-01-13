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
module storage_wrapper
    use iso_c_binding
    use mod_parameter
    use mod_storage

    implicit none
  
    public

contains
  
    subroutine storage_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(storage), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine storage_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine storage_set_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(storage), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%coefficient = var2
    end subroutine

    subroutine storage_get_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%coefficient)
    end subroutine

    subroutine storage_set_regression(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        var%regression = val
    end subroutine

    subroutine storage_get_regression(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(storage), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%regression
    end subroutine
end module