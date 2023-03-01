module mod_halflife
    use datetime_module
    
    use mod_parameter

    real, parameter :: xlog2 = log(2.)

    type, public :: HalfLife
        type(parameter) :: time
        real, allocatable :: value(:)
    contains
        procedure :: init => init_halflife
    end type

contains

    subroutine init_halflife(self, deltat)
        class(HalfLife), intent(inout) :: self
        type(timedelta), intent(in) :: deltat(:)

        real :: val

        if (.not. allocated(self%value)) then
            allocate(self%value(size(deltat)))
        endif

        val = self%time%value * 30.41 * 86400.  ! Months to seconds
        print*, "halflife", val
        if (val > 0.) then
            self%value(:) = 1. / (1. - exp(-xlog2 * deltat%total_seconds() / val))
        else
            self%value(:) = 1.
        endif

    end subroutine init_halflife

end module mod_halflife