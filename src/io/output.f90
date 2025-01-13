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
module mod_output
    use datetime_module

    use mod_watershed
    use mod_abstract_input_output

    implicit none
    private
    integer :: iul

    type, extends(abstract_input_output), public :: output
    contains
        procedure :: init => initialize_output
        procedure :: write
        final :: destroy_output
    end type

contains

    subroutine destroy_output(self)
        type(output), intent(inout) :: self
        
        if (allocated(self%data)) deallocate(self%data)
        if (allocated(self%dates)) deallocate(self%dates)
    end subroutine

    subroutine initialize_output(self, ntimestep, nwatershed)
        class(output), intent(inout) :: self
        integer, intent(in) :: ntimestep
        integer, intent(in) :: nwatershed

        self%nwatershed = nwatershed
        self%ntimestep = ntimestep
        if (allocated(self%data)) deallocate(self%data)
        allocate(self%data(self%ntimestep, self%nwatershed))
        self%data(:, :) = 0.0
    end subroutine initialize_output

    subroutine write(self, file, watersheds, dates, istart, iend)
        class(output), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(watershed), intent(in) :: watersheds(:)
        type(datetime), intent(in) :: dates(:)
        integer, optional, intent(in) :: istart
        integer, optional, intent(in) :: iend

        integer :: kstart
        integer :: kend
        integer :: ierr
        integer :: i
        character(len=32) :: fmt

        kstart = 1
        if (present(istart)) kstart = istart
        kend = self%ntimestep
        if (present(iend)) kend = iend

        open (action='write', file=file, iostat=ierr, newunit=iul)

        ! Header
        if (self%nwatershed == 1) then
            write(fmt, '("(A19,", A, " I15)")') '";"'
        else
            write(fmt, '("(A19, ", A, I0, "(I15, ", A, "), I15)")') &
                '";"', self%nwatershed - 1, '";"'
        endif
        write(iul, trim(fmt)) "Date", (watersheds(i)%id_watershed, i = 1, self%nwatershed)

        ! Data
        if (self%nwatershed == 1) then
            write(fmt, '("(A,", A, " F15.5)")') '";"'
        else
            write(fmt, '("(A, ", A, I0, "(F15.5, ", A, "), F15.5)")') &
                '";"', self%nwatershed - 1, '";"'
        endif
        do i = kstart, kend
            write(iul, fmt) dates(i)%strftime("%F %H:%M:%S"), self%data(i, :)
        enddo
        close(iul)

    end subroutine write

end module mod_output