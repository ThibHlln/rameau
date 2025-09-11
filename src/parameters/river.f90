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
module mod_river
    use mod_parameter
    use mod_delay_flow

    type :: river
        real, allocatable :: obslim(:)
        type(parameter) :: area = parameter(value=1, opti=.false., bounds=.false.)
        type(parameter) :: exchange_riverflow = parameter(value=0, opti=.false., bounds=.false.)

        type(delay_flow) :: concentration = delay_flow( &
            time = parameter( &
                value=0, opti=.false., lower=0, upper=10, sameas=0 &
            ) &
        )
        type(delay_flow) :: propagation = delay_flow( &
            time = parameter( &
                value=0, opti=.false., lower=0, upper=45, sameas=0 &
            ) &
        )
        real :: weight = 1.
        real :: area_cum = 0.
        real :: area_corr = 0.

    end type river

end module mod_river