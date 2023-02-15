module mod_io
    use iso_fortran_env, only : stderr => error_unit

    implicit none
    private

    integer :: ierr

    public :: open_file, count_lines

contains

    subroutine open_file(file_name, iul, skiprows)
        character(len=*), intent(in) :: file_name
        integer, intent(inout) :: iul
        integer, optional, intent(in) :: skiprows
        integer :: i
        integer :: skip

        logical :: file_exists

        skip = 0
        if (present(skiprows)) skip = skiprows

        ierr = 0
        inquire(file=file_name, exist=file_exists)
        if (.not. file_exists) then
            write(stderr, '(3a)') 'Error: "', file_name, '" not found'
            error stop
        end if

        open (action='read', file=file_name, iostat=ierr, newunit=iul)
        if (ierr /= 0) then
            write(stderr, '(3a)') 'Error: Opening "', file_name, '" failed'
            error stop
        end if

        if (skip > 0) then
            do i = 1, skip
                read(iul, *)
            enddo
        endif
    end subroutine open_file

    subroutine count_lines(file, nlines, skiprows)
        character(len=*), intent(in) :: file
        integer, optional, intent(in) :: skiprows
        integer, intent(out) :: nlines
        integer :: iul
        integer :: skip

        skip = 0
        if (present(skiprows)) skip = skiprows

        call open_file(file, iul, skip)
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
