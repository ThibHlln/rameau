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
module mod_abstract_input_output
    use mod_my_date

    implicit none

    type :: abstract_input_output
        real, allocatable :: data(:, :)
        type(my_date), allocatable :: dates(:)
        integer :: ntimestep = 0
        integer :: nwatershed = 0
        real :: nodata = 1e+20
        type(my_date) :: start ! Only needed if read from file
        integer :: delta ! Only needed if read from file
    contains
        procedure :: allocate_from_integer
        procedure :: transform
    end type

contains

    subroutine allocate_from_integer(self, ntimestep, nwatershed)
        class(abstract_input_output), intent(inout) :: self
        integer, intent(in) :: ntimestep
        integer, intent(in) :: nwatershed

        self%ntimestep = ntimestep
        self%nwatershed = nwatershed
        if (allocated(self%dates)) deallocate(self%dates)
        if (allocated(self%data)) deallocate(self%data)
        allocate(self%dates(self%ntimestep))
        allocate(self%data(self%ntimestep, self%nwatershed))
        self%data = 0.0
    end subroutine allocate_from_integer

    subroutine transform(self, label)
        class(abstract_input_output), intent(inout) :: self
        character(len=*), intent(in) :: label

        if (label == "square root") then
            where(self%data /= self%nodata) self%data = sqrt(self%data)
        else if (label == "inverse") then
            where(self%data == 0) self%data = self%nodata
            where(self%data /= self%nodata)  self%data = 1 / self%data
        else if (label == "fifth root") then
            where(self%data /= self%nodata) self%data = self%data ** (1./5.)
        else if (label == "log") then
            where(self%data == 0) self%data = self%nodata
            where(self%data /= self%nodata) self%data = log(self%data)
        endif
    end subroutine transform

end module mod_abstract_input_output