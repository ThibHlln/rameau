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
module river_wrapper
    use iso_c_binding
    use mod_parameter
    use mod_river

    implicit none
  
    public

contains
  
    subroutine river_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(river), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine river_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine river_set_area(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%area = var2
        var%area%bounds = .false.
    end subroutine

    subroutine river_get_area(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%area)
    end subroutine

    subroutine river_set_minimum_riverflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%minimum_riverflow = var2
        var%minimum_riverflow%bounds = .false.
    end subroutine

    subroutine river_get_minimum_riverflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%minimum_riverflow)
    end subroutine

    subroutine river_set_concentration(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%concentration%time = var2
    end subroutine

    subroutine river_get_concentration(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%concentration%time)
    end subroutine

    subroutine river_set_propagation(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(river), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%propagation%time = var2
    end subroutine

    subroutine river_get_propagation(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%propagation%time)
    end subroutine

    subroutine river_set_weight(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(river), pointer :: var
        call c_f_pointer(ptr, var)

        var%weight = val
    end subroutine

    subroutine river_set_float(ptr, val, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        integer(c_int), intent(in) :: id

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        if (id == 0) then
            var%area_corr = val
        else if (id == 1) then
            var%area_cum = val
        else if (id == 2) then
            var%weight = val
        endif
    end subroutine

    subroutine river_get_float(ptr, val, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        integer(c_int), intent(in) :: id

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        if (id == 0) then
            val = var%area_corr
        else if (id == 1) then
            val = var%area_cum
        else if (id == 2) then
            val = var%weight
        endif
    end subroutine

    subroutine river_set_obslim(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val(2)

        type(river), pointer :: var
        call c_f_pointer(ptr, var)

        if (allocated(var%obslim)) deallocate(var%obslim)
        allocate(var%obslim(2))
        var%obslim = val
    end subroutine

    subroutine river_get_obslim(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val(2)

        type(river), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%obslim)) then
            val = var%obslim
        endif
    end subroutine

end module