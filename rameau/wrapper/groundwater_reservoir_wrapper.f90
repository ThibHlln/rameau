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
module groundwater_reservoir_wrapper
    use iso_c_binding
    use mod_groundwater_reservoir, only : groundwater_reservoir
    use mod_parameter, only : parameter
    use mod_overflow

    implicit none
  
    public

contains
  
    subroutine groundwater_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(groundwater_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine groundwater_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine groundwater_reservoir_set_exchanges(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%exchanges = var2
    end subroutine

    subroutine groundwater_reservoir_get_exchanges(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%exchanges)
    end subroutine

    subroutine groundwater_reservoir_set_halflife_baseflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife%tbaseflow = var2
    end subroutine

    subroutine groundwater_reservoir_get_halflife_baseflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife%tbaseflow)
    end subroutine

    subroutine groundwater_reservoir_set_halflife_drainage(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife%tdrain = var2
    end subroutine

    subroutine groundwater_reservoir_get_halflife_drainage(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife%tdrain)
    end subroutine

    subroutine groundwater_reservoir_set_overflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater_reservoir), pointer :: var
        type(overflow), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%overflow = var2
    end subroutine

    subroutine groundwater_reservoir_get_overflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%overflow)
    end subroutine

    subroutine groundwater_reservoir_set_h(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: v

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        var%h = v
    end subroutine

    subroutine groundwater_reservoir_get_h(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: v

        type(groundwater_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        v = var%h
    end subroutine

    subroutine groundwater_reservoir_transfer(ptr, seepage, deltat, &
            baseflow, drainage, gw_overflow, exchanges) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: seepage
        integer(c_int), intent(in) :: deltat
        real(c_float), intent(out) :: baseflow
        real(c_float), intent(out) :: drainage
        real(c_float), intent(out) :: gw_overflow
        real(c_float), intent(out) :: exchanges

        type(groundwater_reservoir), pointer :: var
        real :: flow
        real :: h

        call c_f_pointer(ptr, var)
        call var%halflife%init(deltat)
        call var%overflow%halflife%init(deltat)
        call var%drain(seepage, flow, gw_overflow, h)
        call var%get_baseflow(flow, baseflow)
        call var%get_drainage(flow, drainage)
        call var%ext_drain(baseflow, exchanges)
    end subroutine
end module