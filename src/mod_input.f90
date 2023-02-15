module mod_input
    use iso_fortran_env, only : stderr => error_unit

    use datetime_module

    use mod_io, only : open_file, count_lines

    implicit none
    private

    integer :: iul

    type, public :: Input
        character(len=:), allocatable :: file
        real, allocatable :: data(:, :)
        type(datetime), allocatable :: dates(:)
        integer :: ntimesteps
        integer :: nbasin
        type(datetime) :: start
        integer :: delta
    contains
        procedure :: initialize
        procedure :: read_data => read_one_file
        procedure, private :: parse_dates
    end type

contains

    subroutine initialize(self, file, nbasin, start, delta)
        class(Input), intent(inout) :: self
        character(len=*), intent(in) :: file
        integer, intent(in) :: nbasin
        type(datetime), intent(in) :: start
        integer, intent(in) :: delta

        self%nbasin = nbasin
        self%file = file
        self%start = start
        self%delta = delta

        call count_lines(self%file, self%ntimesteps, skiprows=1)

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

    subroutine read_one_file(self)
        class(Input), intent(inout) :: self

        integer :: i
        integer :: ierr
        integer :: ival
        character(len=30 + (self%nbasin) * 30) :: buffer

        call open_file(self%file, iul, skiprows=1)

        do i = 1, self%ntimesteps
            read (iul, "(a)", iostat=ierr) buffer
            call self%parse_dates(buffer, i, ival)
            read(buffer(ival:), *, iostat=ierr) self%data(i, :)
            if (ierr /= 0) then
                write(stderr, *) 'Error: error in reading the file "', self%file, '".'
                error stop
            endif
        enddo
        close(iul)
    end subroutine read_one_file

    subroutine parse_dates(self, buffer, iline, ival)
        class(Input), intent(inout) :: self
        character(len=*), intent(in) :: buffer
        integer, intent(in) :: iline
        integer, intent(out) :: ival

        integer :: islash(4)
        character(len=:), allocatable :: time_fmt

        islash(1) = index(buffer, "/")
        islash(2) = index(buffer(sum(islash(:1))+1:), "/")
        islash(3) = index(buffer(sum(islash(:2))+1:), ":")
        islash(4) = index(buffer(sum(islash(:3))+1:), ":")
        if ((islash(1) /= 0.) .and. (islash(2) /= 0.)) then
            if (islash(3) == 0) then
                time_fmt = "%d/%m/%Y"
                ival = sum(islash(:2)) + 5
            else if (islash(4) == 0) then
                time_fmt = "%d/%m/%Y %H:%M"
                ival = sum(islash(:3)) + 3
            else
                time_fmt = "%d/%m/%Y %H:%M:%S"
                ival = sum(islash(4:)) + 3
            endif
            self%dates(iline) = strptime(buffer, time_fmt)
        else if ((islash(1) /= 0.)) then
            write(stderr, *) 'Error: error in reading dates in "', self%file, '".'
            error stop
        else
            ival = 1
            self%dates(iline) = self%start + timedelta(seconds=self%delta*(iline - 1))
        endif
    end subroutine parse_dates
end module mod_input