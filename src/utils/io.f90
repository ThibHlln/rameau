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
module mod_io
    use tomlf_error, only : toml_error, make_error
    use stdlib_ascii, only: is_blank
    use iso_c_binding, only: c_int16_t, c_null_char
    use mod_c_interface, only: c_setlocale

    implicit none
    private

    integer :: ierr

    public :: open_file, count_lines, count_columns
    public :: create_directory
    public :: trim_full

    interface
        function mkdir(path, mode) bind(c, name="mkdir")
            use iso_c_binding
            integer(c_int) :: mkdir
            character(kind=c_char, len=1) :: path(*)
            integer(c_int16_t), value :: mode
        end function mkdir
    end interface

contains

    subroutine open_file(file_name, iul, skiprows, error)
        character(len=*), intent(in) :: file_name
        integer, intent(inout) :: iul
        integer, optional, intent(in) :: skiprows
        type(toml_error), allocatable, intent(out) :: error
        integer :: i
        integer :: skip

        logical :: file_exists
        character(len=1024) :: message

        skip = 0
        if (present(skiprows)) skip = skiprows

        ierr = 0
        inquire(file=file_name, exist=file_exists)
        if (.not. file_exists) then
            write(message, '(3a)')'"', trim(file_name), '" filepath not found.'
            call make_error(error, trim(message))
            return
        end if

        open (action='read', file=file_name, iostat=ierr, newunit=iul)
        if (ierr /= 0) then
            write(message, '(3a)')'Error in opening "', file_name, '".'
            call make_error(error, trim(message))
            return
        end if

        if (skip > 0) then
            do i = 1, skip
                read(iul, *, iostat=ierr)
                if (ierr /= 0) then
                    write(message, '(3a)')'Error in reading "', trim(file_name), '".'
                    call make_error(error, trim(message))
                    return
                end if
            enddo
        endif
    end subroutine open_file

    subroutine count_lines(file, nlines, skiprows, error)
        character(len=*), intent(in) :: file
        integer, optional, intent(in) :: skiprows
        integer, intent(out) :: nlines
        type(toml_error), allocatable, intent(out) :: error
        integer :: iul
        integer :: skip

        skip = 0
        if (present(skiprows)) skip = skiprows

        call open_file(file, iul, skip, error)
        if (allocated(error)) return
        ierr = 0
        nlines = 0
        do while (ierr >= 0)
            read(iul, *, iostat=ierr) 
            if (ierr >= 0) then
                nlines = nlines + 1
            end if
        end do
        close(iul)
    end subroutine
    
    subroutine count_columns(file, ncols, skiprows, error)
        character(len=*), intent(in) :: file
        integer, optional, intent(in) :: skiprows
        integer, intent(out) :: ncols
        type(toml_error), allocatable, intent(out) :: error
        integer :: iul
        integer :: skip

        character :: c
        logical :: lastblank

        skip = 0
        if (present(skiprows)) skip = skiprows

        call open_file(file, iul, skip, error)
        if (allocated(error)) return

        ierr = 0
        ncols = 0
        lastblank = .true.
        do
            read(iul, '(a)', iostat=ierr, advance='no') c
            if (ierr /= 0) exit
            if (lastblank .and. .not. is_blank(c)) ncols = ncols + 1
            lastblank = is_blank(c)
        end do
        close(iul)
    end subroutine

    subroutine create_directory(name, error)
        character(len=*), intent(in) :: name
        type(toml_error), allocatable, intent(out) :: error

        integer :: i
        logical :: ex

        call c_setlocale()

        inquire(file=trim(name), exist=ex)

        if (.not. ex) then
            i = mkdir(trim(name)//c_null_char, int(o'770', c_int16_t))
            if (i /= 0) then
                call make_error(error, "Cannot create "//trim(name)//" directory")
                return
            endif
        endif
    end subroutine 

    function trim_full(str) result(res)
        implicit none
        character(len=*), intent(in) :: str
        character(len=:), allocatable :: res
        integer :: last
    
        last = len_trim(str)
    
        ! Remove trailing control characters (CR = 13, LF = 10)
        do while (last > 0)
            if (iachar(str(last:last)) == 10 .or. iachar(str(last:last)) == 13) then
                last = last - 1
            else
                exit
            end if
        end do

    res = str(1:last)
end function trim_full

end module mod_io
