module mod_halflife
    use datetime_module
    
    use mod_parameter

    real, parameter :: xlog2 = log(2.)

    type, public :: halflife
        type(parameter) :: time
        real, allocatable :: value(:)
    contains
        procedure :: init => init_halflife
        procedure :: init_halflife
    end type

contains

    subroutine init_halflife(self, deltat, unit)
        class(halflife), intent(inout) :: self
        type(timedelta), intent(in) :: deltat(:)
        character(len=*), optional, intent(in) :: unit

        character(len=:), allocatable :: punit
        real :: val

        punit = "month"
        if (present(unit)) punit = unit

        if (.not. allocated(self%value)) then
            allocate(self%value(size(deltat)))
        endif

        if (punit == "month") then
            val = self%time%value * 30.41 * 86400.  ! Months to seconds
        else
            val = self%time%value ! Given in time steps
        endif

        if (val > 0.) then
            if (punit == "month") then
                self%value(:) = 1. / (1. - exp(-xlog2 * deltat%total_seconds() / val))
            else
                self%value(:) = 1. / (1. - exp(-xlog2 / val))
            endif
        else
            self%value(:) = 1.
        endif

    end subroutine init_halflife

end module mod_halflife