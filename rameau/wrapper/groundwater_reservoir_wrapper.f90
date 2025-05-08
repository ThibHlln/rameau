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

    implicit none
  
    public

contains
  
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