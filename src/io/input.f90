module mod_input
    use stdlib_kinds, only: i8 => int64
    use datetime_module

    use serde_error
    use mod_abstract_input_output
    use mod_io
    use mod_my_date, only: my_date
    use mod_c_interface, only: c_setlocale

    implicit none

    private

    integer(i8) :: ii
    integer :: iul

    public :: check_present_date

    type, extends(abstract_input_output), public :: input
    contains
        procedure :: init => init_input
        procedure :: allocate_from_file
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
        pos%data(:size(t1%dates), :) = t1%data
        pos%data(size(t1%dates) + 1:, :) = t2%data

        pos%dates(:size(t1%dates)) = t1%dates
        pos%dates(size(t1%dates) + 1:) = t2%dates
        pos%ntimestep = t1%ntimestep + t2%ntimestep
        pos%nodata = t1%nodata
        pos%nwatershed = t1%nwatershed
    end function

    subroutine init_input(self, start, delta)
        class(input), intent(inout) :: self
        type(my_date), intent(in) :: start
        integer, intent(in) :: delta


        if (start%date_sec /= huge(ii)) then
            self%start = start
        else
            call self%start%init(datetime(1900, 1, 1))
        endif
        self%delta = delta
    end subroutine

    subroutine allocate_from_file(self, file, error)
        class(input), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        integer :: ntimestep
        integer :: nwatershed
        logical :: present

        call count_lines(file, ntimestep, 1, error)
        if (allocated(error)) return

        call count_columns(file, nwatershed, 1, error)
        if (allocated(error)) return

        call check_present_date(file, present, error)
        if (allocated(error)) return

        if (present) then
            nwatershed = nwatershed - 1
        endif

        call self%allocate_from_integer(ntimestep, nwatershed)
    end subroutine

    subroutine check_present_date(file, present, error)
        character(len=*), intent(in) :: file
        logical, intent(out) :: present
        type(error_type), allocatable, intent(out) :: error

        character(len=30) :: buffer
        integer :: islash

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        present = .false.

        read (iul, "(A)") buffer
        islash = index(buffer, "/")
        
        if (islash /= 0) then
            present = .true.
        endif

        close(iul)
    end subroutine

    subroutine read_one_file(self, file, error)
        class(input), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: ierr
        integer :: ival
        character(len=30 + (self%nwatershed) * 30) :: buffer
        character(len=1024) :: message
        logical :: present

        call c_setlocale()

        call check_present_date(file, present, error)
        if (allocated(error)) return

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        do i = 1, self%ntimestep
            read (iul, '(A)', iostat=ierr) buffer
            if (present) then
                call self%parse_dates(buffer, i, ival, error)
            else
                ival = 1
                call self%dates(i)%init_from_sec( &
                    self%start%date_sec + self%delta*(i - 1) &
                )
            endif
            if (allocated(error)) return
            read(buffer(ival:), *, iostat=ierr) self%data(i, :)
            if (ierr /= 0) then
                write(message, *) 'Error in reading the file "', trim(file), '".'
                call fatal_error(error, trim(message))
                return
            endif
        enddo
        close(iul)
    end subroutine

    subroutine parse_dates(self, buffer, iline, ival, error)
        class(input), intent(inout) :: self
        character(len=*), intent(in) :: buffer
        integer, intent(in) :: iline
        integer, intent(out) :: ival
        type(error_type), allocatable, intent(out) :: error

        integer :: islash(4)
        character(len=:), allocatable :: time_fmt
        character(len=1024) :: message
        character(len=:), allocatable :: tmp

        islash(1) = index(buffer, "/")
        islash(2) = index(buffer(sum(islash(:1))+1:), "/")
        islash(3) = index(buffer(sum(islash(:2))+1:), ":")
        islash(4) = index(buffer(sum(islash(:3))+1:), ":")
        if ((islash(1) /= 0.) .and. (islash(2) /= 0.)) then
            time_fmt = "%d/%m/%Y %H:%M:%S"
            if (islash(3) == 0) then
                ival = sum(islash(:2)) + 5
                tmp = buffer(:ival)//' 00:00:00'
            else if (islash(4) == 0) then
                ival = sum(islash(:3)) + 3
                tmp = buffer(:ival)//':00:00'
            else
                ival = sum(islash(4:)) + 3
                tmp = buffer(:ival)//':00'
            endif
            call self%dates(iline)%init(strptime(tmp, time_fmt))
        else if ((islash(1) /= 0.)) then
            write(message, *) 'Error: error in parsing dates in file'
            call fatal_error(error, trim(message))
            return
        endif
    end subroutine
end module mod_input