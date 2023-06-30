module mod_storage
    use mod_parameter
    type :: storage
        logical :: regression = .false.
        type(parameter) :: coefficient = parameter( &
            value=0, opti=0, min=0.001, max=20, sameas=0 &
        )
        logical :: opti_regression = .false.
    end type
end module mod_storage