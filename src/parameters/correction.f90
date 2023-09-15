module mod_correction
    use mod_parameter

    implicit none

    type :: correction
        type(parameter) :: rainfall = parameter( &
            value=0, opti=.false., lower=-10, upper=10, sameas=0 &
        )
        type(parameter) :: pet = parameter( &
            value=0, opti=.false., lower=-15, upper=15, sameas=0 &
        )
        type(parameter) :: area = parameter( &
            value=1, opti=.false., lower=0.001, upper=7., sameas=0 &
        )
    end type

end module mod_correction
