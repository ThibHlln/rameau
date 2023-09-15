module mod_snow_correction
    use mod_parameter
    type :: snow_correction
        type(parameter) :: temperature = parameter( &
            value=0, lower=-20, upper=20, opti=.false., sameas=0 &
        )
        type(parameter) :: evaporation = parameter( &
            value=0, lower=-20, upper=20, opti=.false., sameas=0 &
        )
        type(parameter) :: rainfall_melting = parameter( &
            value=0, lower=0.001, upper=20, opti=.false., sameas=0 &
        )
        real :: rvalue
        real :: evalue
    contains
        procedure :: init => init_snow_correction
    end type

contains

    subroutine init_snow_correction(self)
        class(snow_correction), intent(inout) :: self

        self%rvalue = self%rainfall_melting%value * 0.01 + 1
        self%evalue = self%evaporation%value * 0.01 + 1
    end subroutine
end module mod_snow_correction