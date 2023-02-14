module mod_output
    use iso_fortran_env, only : stderr => error_unit
    use mod_input
    use mod_basin_tree
    use datetime_module

    implicit none
    private
    integer :: iul

    type, public :: Output
        real, allocatable :: data(:, :)
        integer :: ntimesteps
        integer :: nbasin
    contains
        procedure, private :: allocate
        procedure :: initialize
        procedure :: write
    end type

contains
    subroutine initialize(self, rainfall, basin_tree)
        class(Output), intent(inout) :: self
        type(Input), intent(in) :: rainfall
        type(BasinTree), intent(in) :: basin_tree
        self%nbasin = basin_tree%nbasin
        self%ntimesteps = rainfall%ntimesteps
        call self%allocate()
    end subroutine initialize

    subroutine allocate(self)
        class(Output), intent(inout) :: self
        allocate(self%data(self%ntimesteps, self%nbasin))
        self%data(:, :) = 0
    end subroutine allocate

    subroutine write(self, file)
        class(Output), intent(inout) :: self
        character(len=*), intent(in) :: file
        integer :: ierr
        integer :: i

        character(len=32) :: fmt

        open (action='write', file=file, iostat=ierr, newunit=iul)

        write(fmt, '("(", I10, "(A, ", A, "), A)")') self%nbasin-1, '";"'
        write(iul, trim(fmt)) (basins(i)%name, i = 1, self%nbasin)

        write(fmt, '("(", I10, "(F10.6, ", A, "), F10.6)")') self%nbasin-1, '";"'
        do i = 1, self%ntimesteps
            write(iul, fmt) self%data(i, :)
        enddo
        close(iul)

    end subroutine write

end module mod_output