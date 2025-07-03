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
module mod_input
    use stdlib_kinds, only: i8 => int64
    use datetime_module

    use tomlf_error, only : toml_error, make_error
    use mod_abstract_input_output
    use mod_io
    use mod_my_date, only: my_date
    use mod_c_interface, only: c_setlocale

    implicit none

    private

    type :: separator ! Describe separator for reading date
        character(len=1) :: sep
        character(len=17) :: fmt
        integer :: pos(2)
        integer :: end
    end type

    type, extends(abstract_input_output), public :: input
    contains
        procedure :: init => init_input
        procedure :: allocate_from_file
        procedure :: read_data => read_one_file
        procedure, private :: parse_dates
        procedure, private, pass(this) :: add
        generic, public :: operator(+) => add
        procedure, private, pass(this) :: copy
        generic, public :: assignment(=) => copy
    end type

    type(separator) :: seps(2) = [ &
        separator( &
            sep="/", fmt="%d/%m/%Y %H:%M:%S", pos=[3, 3], end=5 &
        ), &
        separator( &
            sep="-", fmt="%Y-%m-%d %H:%M:%S", pos=[5, 3], end=3 &
        ) &
    ]

    integer(i8) :: ii
    integer :: iul

    public :: check_present_date

contains

    pure function add(this, that) result(pos)
        class(input), intent(in) :: this, that
        type(input) :: pos

        allocate( &
            pos%data( &
                size(this%dates) + size(that%dates), size(this%data, dim=2) &
            ) &
        )
        allocate( &
            pos%dates( &
                size(this%dates) + size(that%dates) &
            ) &
        )
        pos%data(:size(this%dates), :) = this%data
        pos%data(size(this%dates) + 1:, :) = that%data

        pos%dates(:size(this%dates)) = this%dates
        pos%dates(size(this%dates) + 1:) = that%dates
        pos%ntimestep = this%ntimestep + that%ntimestep
        pos%nodata = this%nodata
        pos%nwatershed = this%nwatershed
    end function

    pure subroutine copy(this, that)
        class(input), intent(inout) :: this
        class(input), intent(in) :: that

        if (allocated(this%data)) deallocate(this%data)
        if (allocated(that%data)) then
            allocate(this%data, source=that%data)
            this%data = that%data
        endif
        if (allocated(this%dates)) deallocate(this%dates)
        if (allocated(that%dates)) then
            allocate(this%dates, source=that%dates)
            this%dates = that%dates
        endif

        this%ntimestep = that%ntimestep
        this%nwatershed = that%nwatershed
        this%nodata = that%nodata
        this%start = that%start
        this%delta = that%delta
    end subroutine

    subroutine init_input(self, start, delta)
        class(input), intent(inout) :: self
        type(my_date), intent(in) :: start
        integer, intent(in) :: delta

        ! If date not initialized, default to 1900-01-01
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
        type(toml_error), allocatable, intent(out) :: error

        integer :: ntimestep
        integer :: nwatershed
        integer :: present

        call count_lines(file, ntimestep, 1, error)
        if (allocated(error)) return

        ! Number of columns is number of watersheds
        call count_columns(file, nwatershed, 1, error)
        if (allocated(error)) return

        call check_present_date(file, present, error)
        if (allocated(error)) return

        ! If dates column present, number of watersheds minus 1 column
        nwatershed = nwatershed - present

        call self%allocate_from_integer(ntimestep, nwatershed)
    end subroutine

    subroutine check_present_date(file, present, error)
        character(len=*), intent(in) :: file
        integer, intent(out) :: present
        type(toml_error), allocatable, intent(out) :: error

        character(len=1024) :: buffer
        character(len=19) :: buffer_date
        integer :: islash(3)
        integer :: i

        islash = 0
        present = 0

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        read (iul, "(A)") buffer ! read the first line of data
        buffer_date = trim(buffer)

        ! present = 1 if year-month-day
        do i = 1, 2
            islash(1) = index(buffer_date, seps(i)%sep)
            islash(2) = index(buffer_date(sum(islash(:1))+1:), seps(i)%sep)
            if (all(islash(1:2) == seps(i)%pos)) then
                present = present + 1
                exit
            endif
        enddo

        ! present = 2 if 00:00:00.000
        islash(3) = index(buffer_date(sum(islash(:2))+1:), ":")
        if (islash(3) /= 0) then
            present = present + 1
        endif

        close(iul)
    end subroutine

    subroutine read_one_file(self, file, error)
        class(input), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(toml_error), allocatable, intent(out) :: error

        integer :: i
        integer :: ierr
        integer :: ival
        character(len=30 + (self%nwatershed) * 30) :: buffer
        character(len=1024) :: message
        integer :: present

        call c_setlocale()

        call check_present_date(file, present, error)
        if (allocated(error)) return

        if ((present == 0)) then
            if (self%start%date_sec == huge(ii) .or. (self%delta == 0)) then
                write(message, *) 'No defined time step for reading "', trim(file), '".'
                call make_error(error, trim(message))
                return
            endif
        endif

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        do i = 1, self%ntimestep
            read (iul, '(A)', iostat=ierr) buffer
            if (present /= 0) then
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
                call make_error(error, trim(message))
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
        type(toml_error), allocatable, intent(out) :: error

        integer :: islash(4)
        character(len=:), allocatable :: time_fmt
        character(len=1024) :: message
        character(len=:), allocatable :: tmp
        integer :: i
        character(len=19) :: buffer_date

        buffer_date = buffer(1:19)

        do i = 1, 2
            islash(1) = index(buffer_date, seps(i)%sep)
            islash(2) = index(buffer_date(sum(islash(:1))+1:), seps(i)%sep)
            if (all(islash(1:2) == seps(i)%pos)) then
                time_fmt = seps(i)%fmt
                exit
            endif
        enddo
        
        if (.not. allocated(time_fmt)) then
            write(message, *) 'Input file row starting by ', buffer_date, 'not recognized.'
            call make_error(error, trim(message))
            return
        endif

        islash(3) = index(buffer_date(sum(islash(:2))+1:), ":")
        islash(4) = index(buffer_date(sum(islash(:3))+1:), ":")
        if (islash(3) == 0) then
            ival = sum(islash(:2)) + seps(i)%end
            tmp = buffer_date(:ival)//'00:00:00'
        else if (islash(4) == 0) then
            ival = sum(islash(:3)) + 2
            tmp = buffer_date(:ival)//':00'
            ival = ival + 1
        else
            ival = 20
            tmp = buffer_date
        endif
        call self%dates(iline)%init(strptime(tmp, time_fmt))
    end subroutine
end module mod_input