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
module mod_states
    implicit none

    type :: states
        real :: h_thornthwaite
        real :: h_edijatno
        real :: h_transfer
        real :: h_snow
        real :: r_snow
        real, allocatable :: h_groundwater(:)
        real :: h_pump_riv
        real :: h_pump_gw
        real :: gm_pump_riv
        real :: gm_pump_gw
        real, allocatable :: q_local(:)
        real, allocatable :: q_outlet(:)
    contains
        procedure :: allocate
    end type

contains

    subroutine allocate(self, nres, nloc, nout)
        class(states), intent(inout) :: self
        integer, intent(in) :: nres
        integer, intent(in) :: nloc
        integer, intent(in) :: nout

        if (allocated(self%h_groundwater)) deallocate(self%h_groundwater)
        allocate(self%h_groundwater(nres))
        self%h_groundwater = 0.0

        if (allocated(self%q_local)) deallocate(self%q_local)
        allocate(self%q_local(nloc))
        self%q_local = 0.0

        if (allocated(self%q_outlet)) deallocate(self%q_outlet)
        allocate(self%q_outlet(nout))
        self%q_outlet = 0.0
    end subroutine
end module mod_states