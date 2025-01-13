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
module mod_multiple_inputs
    use datetime_module
    use serde_error
    use mod_io
    use mod_input
    use mod_my_date

    implicit none
    private
    
    integer :: iul
    integer :: ierr
    integer :: nlines

    type, public, extends(input) :: multiple_inputs
    contains
        procedure :: allocate_from_file
        procedure :: read_data => read_multiple_files
    end type

contains
    subroutine allocate_from_file(self, file, error)
        class(multiple_inputs), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        character(len=1000) :: file_meteo
        integer :: ntimestep, ntimestep2
        integer :: nwatershed_prev, nwatershed
        logical :: present
        integer :: i

        ntimestep2 = 0
        call count_lines(file, nlines, error=error)
        if (allocated(error)) return
        call open_file(file, iul, error=error)
        if (allocated(error)) return
        do i = 1, nlines
            present = .false.
            read(iul, '(A)', iostat=ierr) file_meteo
            call count_lines(file_meteo, ntimestep, skiprows=1, error=error)
            if (allocated(error)) return
            ntimestep2 = ntimestep2 + ntimestep

            call count_columns(file_meteo, nwatershed, 1, error)
            if (allocated(error)) return

            call check_present_date(file_meteo, present, error)
            if (allocated(error)) return

            if (present) then
                nwatershed = nwatershed - 1
            endif

            if ((i > 1) .and. (nwatershed_prev /= nwatershed)) then
                call fatal_error( &
                    error, &
                    "Inconsistent number of columns between multiple meteo files" &
                )
            endif
            nwatershed_prev = nwatershed
        enddo
        close(iul)

        call self%allocate_from_integer(ntimestep2, nwatershed)
    end subroutine allocate_from_file

    subroutine read_multiple_files(self, file, error)
        class(multiple_inputs), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        type(input) :: local
        character(len=1000) :: file2
        integer :: i, j
        integer :: pindice
        integer :: indice
        type(my_date) :: start
        type(datetime) :: start_tmp

        call open_file(file, iul, error=error)
        if (allocated(error)) return

        indice = 0
        pindice = 0
        start = self%start
        do i = 1, nlines
            read(iul, '(A)', iostat=ierr) file2
            call local%init(start, self%delta)
            call local%allocate_from_file(file2, error)
            if (allocated(error)) return
            call local%read_data(file2, error)
            if (allocated(error)) return
            if (self%nwatershed /= local%nwatershed) then
               call fatal_error(error, "Error: inconsistent number of columns in input files")
               return
            endif
            do j = 1, local%ntimestep
                indice = pindice + j
                self%dates(indice) = local%dates(j)
                self%data(indice, :) = local%data(j, :)
            enddo
            pindice = indice
            start_tmp = self%dates(pindice)%date + timedelta(seconds=self%delta)
            call start%init(start_tmp)
        enddo
        close(iul)
    end subroutine read_multiple_files

end module mod_multiple_inputs