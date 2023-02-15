module mod_output
    use iso_fortran_env, only : stderr => error_unit
    use datetime_module

    use mod_basin

    implicit none
    private
    integer :: iul

    type, public :: Output
        real, allocatable :: data(:, :)
        integer :: ntimesteps
        integer :: nbasins

    contains
        procedure :: initialize
        procedure :: write
    end type

contains
    subroutine initialize(self, ntimesteps, nbasins)
        class(Output), intent(inout) :: self
        integer, intent(in) :: ntimesteps
        integer, intent(in) :: nbasins

        self%nbasins = nbasins
        self%ntimesteps = ntimesteps
        allocate(self%data(self%ntimesteps, self%nbasins))
        self%data(:, :) = 0
    end subroutine initialize

    subroutine write(self, file, basins)
        class(Output), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(Basin), intent(in) :: basins(:)
        integer :: ierr
        integer :: i

        character(len=32) :: fmt

        open (action='write', file=file, iostat=ierr, newunit=iul)

        write(fmt, '("(", I10, "(A, ", A, "), A)")') self%nbasins-1, '";"'
        write(iul, trim(fmt)) (basins(i)%name, i = 1, self%nbasins)

        write(fmt, '("(", I10, "(F10.6, ", A, "), F10.6)")') self%nbasins-1, '";"'
        do i = 1, self%ntimesteps
            write(iul, fmt) self%data(i, :)
        enddo
        close(iul)

    end subroutine write

end module mod_output