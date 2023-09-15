module mod_overflow
    use mod_parameter
    use mod_halflife

    type :: overflow
        type(halflife) :: halflife = halflife( &
            time=parameter( &
                value=0, opti=.false., sameas=0, lower=0.001, upper=20 &
            ) &
        )
        type(parameter) :: threshold = parameter( &
            value=0, opti=.false., sameas=0, lower=0, upper=9999 &
        )
        character(len=20) :: loss = "no"
    end type overflow

end module mod_overflow