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
    use mod_snow_reservoir

    implicit none
  
    public

contains
  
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