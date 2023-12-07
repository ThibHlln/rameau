module mod_abstract_input_output
    use mod_my_date

    implicit none

    type :: abstract_input_output
        real, allocatable :: data(:, :)
        type(my_date), allocatable :: dates(:)
        integer :: ntimestep = 0
        integer :: nbasin = 0
        integer :: nodata = -2
        type(my_date) :: start ! Only needed if read from file
        integer :: delta ! Only needed if read from file
    contains
        procedure :: allocate_from_integer
        procedure :: transform
    end type

contains

    subroutine allocate_from_integer(self, ntimestep, nbasin)
        class(abstract_input_output), intent(inout) :: self
        integer, intent(in) :: ntimestep
        integer, intent(in) :: nbasin

        self%ntimestep = ntimestep
        self%nbasin = nbasin
        if (allocated(self%dates)) deallocate(self%dates)
        if (allocated(self%data)) deallocate(self%data)
        allocate(self%dates(self%ntimestep))
        allocate(self%data(self%ntimestep, self%nbasin))
        self%data(:, :) = 0.0
    end subroutine allocate_from_integer

    subroutine transform(self, label)
        class(abstract_input_output), intent(inout) :: self
        character(len=*), intent(in) :: label

        if (label == "square root") then
            where(self%data(:, :) /= self%nodata) self%data(:, :) = sqrt(self%data(:, :))
        else if (label == "inverse") then
            where(self%data(:, :) == 0) self%data(:, :) = self%nodata
            where(self%data(:, :) /= self%nodata)  self%data(:, :) = 1 / self%data(:, :)
        else if (label == "fifth root") then
            where(self%data(:, :) /= self%nodata) self%data(:, :) = self%data(:, :) ** (1./5.)
        else if (label == "log") then
            where(self%data(:, :) == 0) self%data(:, :) = self%nodata
            where(self%data(:, :) /= self%nodata) self%data(:, :) = log(self%data(:, :))
        endif
    end subroutine transform

end module mod_abstract_input_output