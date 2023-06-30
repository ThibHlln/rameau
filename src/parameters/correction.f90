module mod_correction
    use mod_parameter

    implicit none

    type :: correction
        type(parameter) :: rainfall = parameter( &
            value=0, opti=0, min=-10, max=10, sameas=0 &
        )
        type(parameter) :: pet = parameter( &
            value=0, opti=0, min=-15, max=15, sameas=0 &
        )
        type(parameter) :: area = parameter( &
            value=1, opti=0, min=0.001, max=7., sameas=0 &
        )
    end type

end module mod_correction
