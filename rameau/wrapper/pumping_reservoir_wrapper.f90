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
module wrapper_pumping_reservoir
    use iso_c_binding
    use mod_pumping_reservoir, only : pumping_reservoir
    use mod_parameter, only : parameter

    implicit none
  
    public

contains
  
    subroutine pumping_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(pumping_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine pumping_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(pumping_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine pumping_reservoir_set_halflife_rise(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(pumping_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife_rise%time = var2
    end subroutine

    subroutine pumping_reservoir_get_halflife_rise(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(pumping_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife_rise%time)
    end subroutine

    subroutine pumping_reservoir_set_halflife_fall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(pumping_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife_fall%time = var2
    end subroutine

    subroutine pumping_reservoir_get_halflife_fall(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(pumping_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife_fall%time)
    end subroutine

    subroutine pumping_reservoir_set_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(pumping_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%coefficient = var2
        var%coefficient%bounds = .false.
    end subroutine

    subroutine pumping_reservoir_get_coefficient(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(pumping_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%coefficient)
    end subroutine
end module