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
module wrapper_parameter
    use iso_c_binding
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine parameter_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(parameter), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine parameter_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine parameter_set_value(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%value = val
    end subroutine

    subroutine parameter_get_value(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%value
    end subroutine

    subroutine parameter_set_lower(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)

        var%lower = val
    end subroutine

    subroutine parameter_get_lower(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%lower
    end subroutine

    subroutine parameter_set_upper(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%upper = val
    end subroutine

    subroutine parameter_get_upper(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%upper
    end subroutine

    subroutine parameter_set_opti(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%opti = val
    end subroutine

    subroutine parameter_get_opti(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%opti
    end subroutine

    subroutine parameter_set_sameas(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        var%sameas = val
    end subroutine

    subroutine parameter_get_sameas(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(parameter), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%sameas
    end subroutine

end module