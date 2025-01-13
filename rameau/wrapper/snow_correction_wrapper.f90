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
module wrapper_snow_correction
    use iso_c_binding
    use mod_snow_correction, only : snow_correction
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine snow_correction_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(snow_correction), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine snow_correction_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine snow_correction_set_rainfall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%rainfall_melting = var2
    end subroutine

    subroutine snow_correction_get_rainfall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%rainfall_melting)
    end subroutine

    subroutine snow_correction_set_pet(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%evaporation = var2
    end subroutine

    subroutine snow_correction_get_pet(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%evaporation)
    end subroutine

    subroutine snow_correction_set_temperature(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_correction), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%temperature = var2
    end subroutine

    subroutine snow_correction_get_temperature(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_correction), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%temperature)
    end subroutine
end module