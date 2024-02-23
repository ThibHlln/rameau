module mod_forecast_parameter
    use mod_my_date
    use kind_parameter, only: i8

    integer(kind=i8), private :: ii

    type :: forecast_parameter
        real :: halflife = 0.
        type(my_date) :: kalman_date
        integer(i8) :: ikalman_start = huge(ii)
    end type

end module
