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
    use mod_tree_sizes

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
        real, allocatable :: h_infl_gw(:)
        real :: gm_pump_riv
        real :: gm_pump_gw
        real, allocatable :: gm_infl_gw(:)
        real, allocatable :: q_local(:)
        real, allocatable :: q_outlet(:)
    contains
        procedure :: allocate
    end type

contains

    subroutine allocate(self, tsizes) !nres, nloc, nout)
        class(states), intent(inout) :: self
        type(tree_sizes), intent(in) :: tsizes

        if (allocated(self%h_groundwater)) deallocate(self%h_groundwater)
        allocate(self%h_groundwater(tsizes%ngw_reservoir))
        self%h_groundwater = 0.0

        if (allocated(self%h_infl_gw)) deallocate(self%h_infl_gw)
        if (allocated(self%gm_infl_gw)) deallocate(self%gm_infl_gw)
        if (tsizes%nmax_infl > 0) then
            allocate(self%h_infl_gw(tsizes%nmax_infl))
            self%h_infl_gw = 0.0
            allocate(self%gm_infl_gw(tsizes%nmax_infl))
            self%gm_infl_gw = 0.0
        endif

        if (allocated(self%q_local)) deallocate(self%q_local)
        allocate(self%q_local(tsizes%nmax_conc))
        self%q_local = 0.0

        if (allocated(self%q_outlet)) deallocate(self%q_outlet)
        allocate(self%q_outlet(tsizes%nmax_prop))
        self%q_outlet = 0.0
    end subroutine
end module mod_states