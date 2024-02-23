module mod_forecast_correction
    use mod_forecast_parameter

    type :: forecast_correction
        character(len=20) :: variable
        type(forecast_parameter) :: groundwater
        type(forecast_parameter) :: river
    end type
end module
