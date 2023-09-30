module mod_io
    use serde_error

    implicit none
    private

    integer :: ierr

    public :: open_file, count_lines

contains

    subroutine open_file(file_name, iul, skiprows, error)
        character(len=*), intent(in) :: file_name
        integer, intent(inout) :: iul
        integer, optional, intent(in) :: skiprows
        type(error_type), allocatable, intent(out) :: error
        integer :: i
        integer :: skip

        logical :: file_exists
        character(len=1024) :: message

        skip = 0
        if (present(skiprows)) skip = skiprows

        ierr = 0
        inquire(file=file_name, exist=file_exists)
        if (.not. file_exists) then
            write(message, '(3a)')'"', file_name, '" not found.'
            call fatal_error(error, trim(message))
            return
        end if

        open (action='read', file=file_name, iostat=ierr, newunit=iul)
        if (ierr /= 0) then
            write(message, '(3a)')'"', file_name, '" not found.'
            call fatal_error(error, trim(message))
            return
        end if

        if (skip > 0) then
            do i = 1, skip
                read(iul, *, iostat=ierr)
                if (ierr /= 0) then
                    write(message, '(3a)')'Error in reading "', file_name, '".'
                    call fatal_error(error, trim(message))
                    return
                end if
            enddo
        endif
    end subroutine open_file

    subroutine count_lines(file, nlines, skiprows, error)
        character(len=*), intent(in) :: file
        integer, optional, intent(in) :: skiprows
        integer, intent(out) :: nlines
        type(error_type), allocatable, intent(out) :: error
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

    end subroutine count_lines

end module mod_io
