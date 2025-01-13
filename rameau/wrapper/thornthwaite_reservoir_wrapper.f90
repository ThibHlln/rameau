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
module wrapper_thornthwaite_reservoir
    use iso_c_binding
    use mod_thornthwaite_reservoir, only : thornthwaite_reservoir
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine thornthwaite_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(thornthwaite_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine thornthwaite_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(thornthwaite_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine thornthwaite_reservoir_set_capacity(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(thornthwaite_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%capacity = var2
    end subroutine

    subroutine thornthwaite_reservoir_get_capacity(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(thornthwaite_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%capacity)
    end subroutine

    subroutine thornthwaite_reservoir_set_sw(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: v

        type(thornthwaite_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        var%sw = v
    end subroutine

    subroutine thornthwaite_reservoir_get_sw(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: v

        type(thornthwaite_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        v = var%sw
    end subroutine

    subroutine thornthwaite_reservoir_production(ptr, rain, pet, runoff, aet, upet) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: rain
        real(c_float), intent(in) :: pet
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: aet
        real(c_float), intent(out) :: upet

        type(thornthwaite_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        call var%production(rain, pet, runoff, aet, upet)
    end subroutine
end module