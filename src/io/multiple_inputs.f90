module mod_multiple_inputs
    use iso_fortran_env, only : stderr => error_unit
    use datetime_module

    use mod_io
    use mod_input

    implicit none
    private
    
    integer :: iul
    integer :: ierr
    integer :: nlines

    type, public, extends(input) :: multiple_inputs
    contains
        procedure :: read_data => read_multiple_files
        procedure :: initialize
    end type

contains
    subroutine initialize(self, file, nbasin, start, delta)
        class(multiple_inputs), intent(inout) :: self
        character(len=*), intent(in) :: file
        integer, intent(in) :: nbasin
        type(datetime), intent(in) :: start
        integer, intent(in) :: delta
        character(len=1000) :: file_meteo

        integer :: ntimesteps = 0
        integer :: i

        self%nbasin = nbasin
        self%file = file
        self%start = start
        self%delta = delta

        self%ntimesteps = 0
        call count_lines(self%file, nlines)
        call open_file(self%file, iul)
        do i = 1, nlines
            read(iul, *, iostat=ierr) file_meteo
            call count_lines(file_meteo, ntimesteps, skiprows=1)
            self%ntimesteps = self%ntimesteps + ntimesteps
        enddo
        close(iul)

        if (allocated(self%dates)) then
            deallocate(self%dates)
        endif
        if (allocated(self%data)) then
            deallocate(self%data)
        endif
        allocate(self%dates(self%ntimesteps))
        allocate(self%data(self%ntimesteps, self%nbasin))
        self%data(:, :) = 0.0
    end subroutine initialize

    subroutine read_multiple_files(self)
        class(multiple_inputs), intent(inout) :: self

        type(Input) :: local
        character(len=1000) :: file
        integer :: i, j
        integer :: pindice
        integer :: indice

        call open_file(self%file, iul)
        indice = 0
        pindice = 0
        do i = 1, nlines
            read(iul, *, iostat=ierr) file
            local%file = file
            call local%initialize( &
                file, &
                self%nbasin, &
                self%start, &
                self%delta &
            )
            call local%read_data()
            if (self%nbasin /= local%nbasin) then
               write(stderr, *) "Error: inconsistent number of columns in input files"
            endif
            do j = 1, local%ntimesteps
                indice = pindice + j
                self%dates(indice) = local%dates(j)
                self%data(indice, :) = local%data(j, :)
            enddo
            pindice = indice
        enddo
        close(iul)
    end subroutine read_multiple_files

end module mod_multiple_inputs