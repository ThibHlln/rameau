module mod_parameter

    implicit none

    type :: parameter
        real :: value = 0
        real :: min = 0
        real :: max = 0
        real :: opti = 0
        real :: sameas = 0
    end type

    interface operator(==)
        module procedure :: equal
    end interface operator(==)

contains

    logical function equal(t1, t2) result(pos)
        type(parameter), intent(in) :: t1, t2

        pos = .false.
        if ( &
            (t1%value == t2%value) .and. &
            (t1%min == t2%min) .and. &
            (t1%max == t2%max) .and. &
            (t1%opti == t2%opti) .and. &
            (t1%sameas == t2%sameas)  &
        ) then
            pos = .true.
        endif
    end function

end module mod_parameter