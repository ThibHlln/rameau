module mod_degree_day
    use mod_parameter
    use datetime_module

    type :: degree_day
        type(parameter) :: coefficient = parameter( &
            value=0, lower=0.001, upper=7, opti=.false., sameas=0 &
        )
        type(parameter) :: temperature = parameter( &
            value=0, lower=-2, upper=2, opti=.false., sameas=0 &
        )
        real, allocatable :: cvalue(:)
    contains
        procedure :: init => init_degree_day
    end type degree_day

contains

    subroutine init_degree_day(self, deltat)
        class(degree_day), intent(inout) :: self
        type(timedelta), intent(in) :: deltat(:)

        if (allocated(self%cvalue)) deallocate(self%cvalue)
        allocate(self%cvalue(size(deltat)))

        self%cvalue(:) = self%coefficient%value * deltat(:)%total_seconds() / 86400.
    end subroutine init_degree_day
end module mod_degree_day