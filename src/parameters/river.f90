module mod_river
    use mod_parameter
    use mod_delay_flow

    type :: river

        type(parameter) :: area = parameter(value=1, opti=0)
        type(parameter) :: minimum_riverflow = parameter(value=0, opti=0)

        type(delay_flow) :: concentration = delay_flow( &
            time = parameter( &
                value=0, opti=0, min=0, max=10, sameas=0 &
            ) &
        )
        type(delay_flow) :: propagation = delay_flow( &
            time = parameter( &
                value=0, opti=0, min=0, max=45, sameas=0 &
            ) &
        )
        real :: weight = 1.

    end type river

end module mod_river