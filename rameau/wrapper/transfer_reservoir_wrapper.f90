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
module transfer_reservoir_wrapper
    use iso_c_binding
    use mod_transfer_reservoir, only : transfer_reservoir
    use mod_parameter, only : parameter
    use mod_overflow

    implicit none
  
    public

contains
  
    subroutine transfer_reservoir_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(transfer_reservoir), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine transfer_reservoir_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine transfer_reservoir_set_runsee(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(transfer_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%runoffseepage = var2
    end subroutine

    subroutine transfer_reservoir_get_runsee(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%runoffseepage)
    end subroutine

    subroutine transfer_reservoir_set_halflife(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(transfer_reservoir), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%halflife%time = var2
    end subroutine

    subroutine transfer_reservoir_get_halflife(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%halflife%time)
    end subroutine

    subroutine transfer_reservoir_set_overflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(transfer_reservoir), pointer :: var
        type(overflow), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%overflow = var2
    end subroutine

    subroutine transfer_reservoir_get_overflow(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%overflow)
    end subroutine

    subroutine transfer_reservoir_set_h(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: v

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        var%h = v
    end subroutine

    subroutine transfer_reservoir_get_h(ptr, v) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: v

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        v = var%h
    end subroutine

    subroutine transfer_reservoir_transfer(ptr, total_runoff, deltat, runoff, seepage, overfl) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: total_runoff
        integer(c_int), intent(in) :: deltat
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: seepage
        real(c_float), intent(out) :: overfl

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        call var%halflife%init(deltat)
        call var%overflow%halflife%init(deltat, "nomonth")
        call var%transf(total_runoff, runoff, seepage, overfl)
    end subroutine

end module