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
module wrapper_forecast_correction
    use iso_c_binding
    use mod_forecast_correction, only : forecast_correction
    use mod_forecast_parameter, only : forecast_parameter
    use mod_parameter, only : parameter
    use mod_utils_strings

    implicit none
  
    public

contains
  
    subroutine forecast_correction_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast_correction), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine forecast_correction_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_correction), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine forecast_correction_set_da_priority(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: val(20 + 1)

        type(forecast_correction), pointer :: var

        call c_f_pointer(ptr, var)
        call copy_string_ctof(val, var%variable)
    end subroutine

    subroutine forecast_correction_get_da_priority(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(out) :: val(20 + 1)

        type(forecast_correction), pointer :: var

        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%variable, val)
    end subroutine
  
    subroutine forecast_correction_set_river(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_correction), pointer :: var
        type(forecast_parameter), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%river = var1
    end subroutine

    subroutine forecast_correction_get_river(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_correction), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%river)
    end subroutine

    subroutine forecast_correction_set_groundwater(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_correction), pointer :: var
        type(forecast_parameter), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%groundwater = var1
    end subroutine

    subroutine forecast_correction_get_groundwater(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_correction), pointer :: var

        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%groundwater)
    end subroutine
end module