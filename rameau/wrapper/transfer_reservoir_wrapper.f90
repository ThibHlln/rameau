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

    implicit none
  
    public

contains
  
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