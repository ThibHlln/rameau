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
module mod_tree_sizes
    type :: tree_sizes
        integer :: ngw_reservoir
        integer :: nmax_conc
        integer :: nmax_prop
        integer :: nmax_infl
    contains
        procedure :: init => init_tree_sizes
    end type

contains

    subroutine init_tree_sizes(self, ngw, nconc, nprop, ninfl)
        class(tree_sizes), intent(inout) :: self
        integer, intent(in) :: ngw
        integer, intent(in) :: nconc
        integer, intent(in) :: nprop
        integer, intent(in) :: ninfl

        self%ngw_reservoir = ngw
        self%nmax_conc = nconc
        self%nmax_prop = nprop
        self%nmax_infl = ninfl
    end subroutine
end module
