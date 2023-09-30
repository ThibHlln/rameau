module mod_output
    use datetime_module

    use mod_basin
    use mod_abstract_input_output

    implicit none
    private
    integer :: iul

    type, extends(abstract_input_output), public :: output
    contains
        procedure :: init => initialize_output
        procedure :: write
    end type

contains

    subroutine initialize_output(self, ntimestep, nbasin)
        class(output), intent(inout) :: self
        integer, intent(in) :: ntimestep
        integer, intent(in) :: nbasin

        self%nbasin = nbasin
        self%ntimestep = ntimestep
        if (allocated(self%data)) deallocate(self%data)
        allocate(self%data(self%ntimestep, self%nbasin))
        self%data(:, :) = 0.0
    end subroutine initialize_output

    subroutine write(self, file, basins, dates, istart, iend)
        class(output), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(basin), intent(in) :: basins(:)
        type(datetime), intent(in) :: dates(:)
        integer, optional, intent(in) :: istart
        integer, optional, intent(in) :: iend

        integer :: kstart
        integer :: kend
        integer :: ierr
        integer :: i
        character(len=32) :: fmt

        kstart = 1
        if (present(istart)) kstart = istart
        kend = self%ntimestep
        if (present(iend)) kend = iend

        open (action='write', file=file, iostat=ierr, newunit=iul)

        ! Header
        if (self%nbasin == 1) then
            write(fmt, '("(A19,", A, " I15)")') '";"'
        else
            write(fmt, '("(A19, ", A, I0, "(I15, ", A, "), I15)")') &
                '";"', self%nbasin - 1, '";"'
        endif
        write(iul, trim(fmt)) "Date", (basins(i)%id_basin, i = 1, self%nbasin)

        ! Data
        if (self%nbasin == 1) then
            write(fmt, '("(A,", A, " F15.5)")') '";"'
        else
            write(fmt, '("(A, ", A, I0, "(F15.5, ", A, "), F15.5)")') &
                '";"', self%nbasin - 1, '";"'
        endif
        do i = kstart, kend
            write(iul, fmt) dates(i)%strftime("%FT%H:%M:%S"), self%data(i, :)
        enddo
        close(iul)

    end subroutine write

end module mod_output