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
module wrapper_snow_reservoir
    use iso_c_binding
    use mod_parameter
    use mod_snow_reservoir
    use mod_degree_day
    use mod_snow_correction

    implicit none
  
    public

contains
  
    subroutine snow_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(snow_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine snow_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine snow_reservoir_set_retention(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%max_retention = var2
    end subroutine

    subroutine snow_reservoir_get_retention(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%max_retention)
    end subroutine

    subroutine snow_reservoir_set_melting(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%soil_melting = var2
    end subroutine

    subroutine snow_reservoir_get_melting(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%soil_melting)
    end subroutine

    subroutine snow_reservoir_set_degree_day(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(degree_day), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%degree_day = var2
    end subroutine

    subroutine snow_reservoir_get_degree_day(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%degree_day)
    end subroutine

    subroutine snow_reservoir_set_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(snow_reservoir), pointer :: var
        type(snow_correction), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%correction = var2
    end subroutine

    subroutine snow_reservoir_set_h(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: v

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        var%h = v
    end subroutine

    subroutine snow_reservoir_get_h(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: v

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        v = var%h
    end subroutine

    subroutine snow_reservoir_set_r(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: v

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        var%r = v
    end subroutine

    subroutine snow_reservoir_get_r(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: v

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        v = var%r
    end subroutine

    subroutine snow_reservoir_get_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%correction)
    end subroutine

    subroutine snow_reservoir_production(ptr, rain, pet, snow, temp, deltat, &
        soilmelt, snowmelt, runoff, aet, upet) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: rain
        real(c_float), intent(in) :: pet
        real(c_float), intent(in) :: snow
        real(c_float), intent(in) :: temp
        integer(c_int), intent(in) :: deltat
        real(c_float), intent(out) :: soilmelt
        real(c_float), intent(out) :: snowmelt
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: aet
        real(c_float), intent(out) :: upet

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)

        ! Mandatory to initialize parameters either if
        ! they were not already initialized or if they changed.
        call var%init(deltat)
        call var%production(rain, pet, snow, temp, soilmelt, snowmelt, &
            runoff, aet, upet)
    end subroutine
end module