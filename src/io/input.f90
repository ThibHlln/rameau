module mod_input
    use datetime_module

    use serde_error
    use mod_abstract_input_output
    use mod_io, only : open_file, count_lines

    implicit none
    private

    integer :: iul

    type, extends(abstract_input_output), public :: input
        character(len=:), allocatable :: file
        type(datetime) :: start
        integer :: delta
    contains
        procedure :: initialize
        procedure :: read_data => read_one_file
        procedure, private :: parse_dates
        procedure :: add
        generic, public :: operator(+) => add
    end type

contains

    function add(t1, t2) result(pos)
        class(input), intent(in) :: t1, t2
        type(input) :: pos

        allocate( &
            pos%data( &
                size(t1%dates) + size(t2%dates), size(t1%data, dim=2) &
            ) &
        )
        allocate( &
            pos%dates( &
                size(t1%dates) + size(t2%dates) &
            ) &
        )
        pos%data(:size(t1%dates), :) = t1%data(:, :)
        pos%data(size(t1%dates) + 1:, :) = t2%data(:, :)

        pos%dates(:size(t1%dates)) = t1%dates(:)
        pos%dates(size(t1%dates) + 1:) = t2%dates(:)
        pos%ntimesteps = t1%ntimesteps + t2%ntimesteps
    end function

    subroutine initialize(self, file, nbasin, start, delta, error)
        class(input), intent(inout) :: self
        character(len=*), intent(in) :: file
        integer, intent(in) :: nbasin
        type(datetime), intent(in) :: start
        integer, intent(in) :: delta
        type(error_type), allocatable, intent(out) :: error

        self%nbasin = nbasin
        self%file = file
        self%start = start
        self%delta = delta

        call count_lines(self%file, self%ntimesteps, 1, error)
        if (allocated(error)) return

        if (allocated(self%dates)) deallocate(self%dates)
        if (allocated(self%data)) deallocate(self%data)
        allocate(self%dates(self%ntimesteps))
        allocate(self%data(self%ntimesteps, self%nbasin))
        self%data(:, :) = 0.0
    end subroutine initialize

    subroutine read_one_file(self, error)
        class(input), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: ierr
        integer :: ival
        character(len=30 + (self%nbasin) * 30) :: buffer
        character(len=1024) :: message

        call open_file(self%file, iul, 1, error)
        if (allocated(error)) return

        do i = 1, self%ntimesteps
            read (iul, "(a)", iostat=ierr) buffer
            call self%parse_dates(buffer, i, ival, error)
            if (allocated(error)) return
            read(buffer(ival:), *, iostat=ierr) self%data(i, :)
            if (ierr /= 0) then
                write(message, *) 'Error: error in reading the file "', self%file, '".'
                call fatal_error(error, trim(message))
                return
            endif
        enddo
        close(iul)
    end subroutine read_one_file

    subroutine parse_dates(self, buffer, iline, ival, error)
        class(input), intent(inout) :: self
        character(len=*), intent(in) :: buffer
        integer, intent(in) :: iline
        integer, intent(out) :: ival
        type(error_type), allocatable, intent(out) :: error

        integer :: islash(4)
        character(len=:), allocatable :: time_fmt
        character(len=1024) :: message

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
            write(message, *) 'Error: error in reading dates in "', self%file, '".'
            call fatal_error(error, trim(message))
            return
        else
            ival = 1
            self%dates(iline) = self%start + timedelta(seconds=self%delta*(iline - 1))
        endif
    end subroutine parse_dates
end module mod_input