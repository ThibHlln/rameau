
module mod_my_timedelta
    use datetime_module

    implicit none

    integer, private :: ii

    type :: my_timedelta
        type(timedelta) :: delta
        integer :: delta_sec = huge(ii)
    contains
        procedure :: init => init_from_timedelta
        procedure :: init_from_sec => init_from_sec_timedelta
    end type

contains

    subroutine init_from_timedelta(self, delta)
        class(my_timedelta), intent(inout) :: self
        type(timedelta), intent(in) :: delta

        self%delta = delta
        self%delta_sec = int(delta%total_seconds())
    end subroutine

    subroutine init_from_sec_timedelta(self, delta_sec)
        class(my_timedelta), intent(inout) :: self
        integer, intent(in) :: delta_sec

        self%delta_sec = delta_sec
        self%delta = timedelta(seconds=delta_sec)
    end subroutine
end module
