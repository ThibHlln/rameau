module mod_multiple_inputs
    use iso_fortran_env, only : stderr => error_unit
    use mod_io
    use mod_input
    use mod_basin_tree, only : BasinTree

    implicit none

    type, extends(Input) :: MultipleInputs
    contains
        procedure :: read_data => read_multiple_files
    end type

contains

    subroutine read_multiple_files(self, basin)
        class(MultipleInputs), intent(inout) :: self
        type(BasinTree), intent(in) :: basin

        type(Input) :: local
        character(len=1000) :: file
        integer :: nlines
        integer :: iul
        integer :: ierr
        integer :: i, j
        integer :: pindice
        integer :: indice
        integer :: ntimesteps = 0

        self%ntimesteps = 0
        call count_lines(self%file, nlines)
        call open_file(self%file, iul)
        do i = 1, nlines
            read(iul, *, iostat=ierr) file
            call count_lines(file, ntimesteps)
            self%ntimesteps = self%ntimesteps + ntimesteps
        enddo
        rewind iul
        do i = 1, nlines
            indice = 0
            pindice = 0
            read(iul, *, iostat=ierr) file
            local%file = file
            call local%read_data(basin)
            if (i == 1) then
                self%nbasin = local%nbasin
                call self%allocate()
            else
                if (self%nbasin /= local%nbasin) then
                    write(stderr, *) "Error: inconsistent number of columns in input files"
                endif
            endif
            do j = 1, local%ntimesteps
                indice = pindice + j
                self%dates(indice) = local%dates(j)
                self%data(indice, :) = local%data(indice, :)
            enddo
            pindice = indice
        enddo
    end subroutine read_multiple_files

end module mod_multiple_inputs