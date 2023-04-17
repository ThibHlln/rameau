module mod_output
    use iso_fortran_env, only : stderr => error_unit
    use datetime_module

    use mod_basin
    use mod_abstract_input_output

    implicit none
    private
    integer :: iul

    type, extends(abstract_input_output), public :: output
    contains
        procedure :: initialize
        procedure :: write
    end type

contains

    subroutine initialize(self, ntimesteps, nbasin)
        class(output), intent(inout) :: self
        integer, intent(in) :: ntimesteps
        integer, intent(in) :: nbasin

        self%nbasin = nbasin
        self%ntimesteps = ntimesteps
        if (allocated(self%data)) deallocate(self%data)
        allocate(self%data(self%ntimesteps, self%nbasin))
        self%data(:, :) = 0
    end subroutine initialize

    subroutine write(self, file, basins)
        class(output), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(basin), intent(in) :: basins(:)
        integer :: ierr
        integer :: i

        character(len=32) :: fmt

        open (action='write', file=file, iostat=ierr, newunit=iul)

        if (self%nbasin == 1) then
            write(fmt, '("(A)")')
        else
            write(fmt, '("(", I10, "(A, ", A, "), A)")') self%nbasin-1, '";"'
        endif
        write(iul, trim(fmt)) (basins(i)%name, i = 1, self%nbasin)

        if (self%nbasin == 1) then
            write(fmt, '("(F10.6)")')
        else
            write(fmt, '("(", I10, "(F10.6, ", A, "), F10.6)")') self%nbasin-1, '";"'
        endif
        do i = 1, self%ntimesteps
            write(iul, fmt) self%data(i, :)
        enddo
        close(iul)

    end subroutine write

end module mod_output