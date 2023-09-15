module mod_storage
    use mod_parameter
    type :: storage
        logical :: regression = .false.
        type(parameter) :: coefficient = parameter( &
            value=0, opti=.false., lower=0.001, upper=20, sameas=0 &
        )
        logical :: opti_regression = .false.
    end type
end module mod_storage