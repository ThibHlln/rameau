module mod_correction
    use mod_parameter

    implicit none

    type :: correction
        type(parameter) :: rainfall = parameter( &
            value=0, opti=0, min=-50, max=50, sameas=0 &
        )
        type(parameter) :: pet = parameter( &
            value=0, opti=0, min=-50, max=50, sameas=0 &
        )
        type(parameter) :: area = parameter( &
            value=0, opti=0, min=-50, max=50, sameas=0 &
        )
    end type

end module mod_correction
