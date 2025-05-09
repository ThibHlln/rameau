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

    implicit none
  
    public

contains
  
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