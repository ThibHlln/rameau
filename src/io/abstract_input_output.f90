module mod_abstract_input_output
    use datetime_module

    implicit none

    type :: abstract_input_output
        real, allocatable :: data(:, :)
        type(datetime), allocatable :: dates(:)
        integer :: ntimesteps
        integer :: nbasin
        integer :: nodata = -2
    contains
        procedure :: transform
    end type

contains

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