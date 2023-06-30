module mod_overflow
    use mod_parameter
    use mod_halflife

    type :: overflow
        type(halflife) :: halflife = halflife( &
            time=parameter( &
                value=0, opti=0, sameas=0, min=0.001, max=20 &
            ) &
        )
        type(parameter) :: threshold = parameter( &
            value=0, opti=0, sameas=0, min=0, max=9999 &
        )
        character(len=20) :: loss = "no"
    end type overflow

end module mod_overflow