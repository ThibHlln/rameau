module mod_overflow
    use mod_parameter
    use mod_halflife

    type :: overflow
        type(halflife) :: halflife = halflife( &
            time=parameter( &
                value=0, opti=0, sameas=0, min=0, max=50 &
            ) &
        )
        type(parameter) :: threshold = parameter( &
            value=0, opti=0, sameas=0, min=0, max=50 &
        )
        character(len=10) :: loss = "no"
    end type overflow

end module mod_overflow