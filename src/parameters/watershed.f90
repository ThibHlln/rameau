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
module mod_watershed
    use mod_correction
    use mod_pumping
    use mod_influence
    use mod_thornthwaite_reservoir
    use mod_edijatno_reservoir
    use mod_transfer_reservoir
    use mod_snow_reservoir
    use mod_groundwater
    use mod_forecast_correction

    use mod_river
    use mod_meteo

    implicit none

    public

    type :: watershed
        character(len=:), allocatable :: name
        integer :: id_watershed = 1
        integer :: iwatershed = 1
        integer :: id_downstream = 0
        integer :: idownstream = 0
        integer, allocatable :: iupstream(:)

        integer :: strahler_order = 1

        logical :: is_source = .false.
        logical :: is_confluence = .false.
        
        logical :: unit_time_step = .false.
        
        type(meteo) :: meteo
        type(forecast_correction) :: forecast

        type(river) :: river
        type(groundwater) :: gw
        
        type(correction) :: correction
        type(thornthwaite_reservoir) :: thornthwaite
        type(edijatno_reservoir) :: edijatno
        type(transfer_reservoir) :: transfer
        type(snow_reservoir) :: snow
        type(pumping) :: pumping
        type(influence) :: influences
    end type
end module mod_watershed
