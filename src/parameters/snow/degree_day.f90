module mod_degree_day
    use mod_parameter
    use datetime_module

    type :: degree_day
        type(parameter) :: coefficient = parameter( &
            value=0, min=0.001, max=7, opti=0, sameas=0 &
        )
        type(parameter) :: temperature = parameter( &
            value=0, min=-2, max=2, opti=0, sameas=0 &
        )
        real, allocatable :: cvalue(:)
    contains
        procedure :: init => init_degree_day
    end type degree_day

contains

    subroutine init_degree_day(self, deltat)
        class(degree_day), intent(inout) :: self
        type(timedelta), intent(in) :: deltat(:)

        if (.not. allocated(self%cvalue)) then
            allocate(self%cvalue(size(deltat)))
        endif

        self%cvalue(:) = self%coefficient%value * deltat(:)%total_seconds() / 86400.
    end subroutine init_degree_day
end module mod_degree_day