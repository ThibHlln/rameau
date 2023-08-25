module mod_multiple_inputs
    use datetime_module

    use serde_error
    use mod_io
    use mod_input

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
        integer :: ntimestep
        integer :: i

        self%ntimestep = 0
        call count_lines(file, nlines, error=error)
        if (allocated(error)) return
        call open_file(file, iul, error=error)
        if (allocated(error)) return
        do i = 1, nlines
            read(iul, *, iostat=ierr) file_meteo
            call count_lines(file_meteo, ntimestep, skiprows=1, error=error)
            if (allocated(error)) return
            self%ntimestep = self%ntimestep + ntimestep
        enddo
        close(iul)

        call self%allocate_from_integer(self%ntimestep)
    end subroutine allocate_from_file

    subroutine read_multiple_files(self, file, error)
        class(multiple_inputs), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        type(Input) :: local
        character(len=1000) :: file2
        integer :: i, j
        integer :: pindice
        integer :: indice

        call open_file(file, iul, error=error)
        if (allocated(error)) return
        indice = 0
        pindice = 0
        do i = 1, nlines
            read(iul, *, iostat=ierr) file2
            call local%initialize( &
                self%nbasin, self%start, self%delta &
            )
            call local%allocate_from_file(file2, error)
            if (allocated(error)) return
            call local%read_data(file2, error)
            if (allocated(error)) return
            if (self%nbasin /= local%nbasin) then
               call fatal_error(error, "Error: inconsistent number of columns in input files")
               return
            endif
            do j = 1, local%ntimestep
                indice = pindice + j
                self%dates(indice) = local%dates(j)
                self%data(indice, :) = local%data(j, :)
            enddo
            pindice = indice
        enddo
        close(iul)
    end subroutine read_multiple_files

end module mod_multiple_inputs