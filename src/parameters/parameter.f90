module mod_parameter

    implicit none

    type :: parameter
        real :: value = 0.
        real :: lower = 0.
        real :: upper = 0.
        logical :: opti = .false.
        integer :: sameas = 0
        logical :: bounds = .true. ! Used only for writing to toml
    end type parameter

    interface operator(==)
        module procedure :: equal
    end interface operator(==)

    interface operator(*)
        module procedure :: parameter_mul_real
        module procedure :: parameter_mul_parameter
    end interface operator(*)
contains

    type(parameter) function parameter_mul_real(t1, const) result(res)
        type(parameter), intent(in) :: t1
        real, intent(in) :: const

        res%value = t1%value * const
        res%lower = t1%lower * const
        res%upper = t1%upper * const
        res%opti = t1%opti
        res%sameas = t1%sameas
        res%bounds = t1%bounds
    end function

    type(parameter) function parameter_mul_parameter(t1, t2) result(res)
        class(parameter), intent(in) :: t1
        class(parameter), intent(in) :: t2

        res%value = t1%value * t2%value
        res%lower = t1%lower * t2%lower
        res%upper = t1%upper * t2%upper
        res%opti = t1%opti
        res%sameas = t1%sameas
        res%bounds = t1%bounds
    end function

    logical function equal(t1, t2) result(pos)
        type(parameter), intent(in) :: t1, t2

        pos = .false.
        if ( &
            (t1%value == t2%value) .and. &
            (t1%lower == t2%lower) .and. &
            (t1%upper == t2%upper) .and. &
            (t1%opti .eqv. t2%opti) .and. &
            (t1%sameas == t2%sameas)  &
        ) then
            pos = .true.
        endif
    end function

end module mod_parameter