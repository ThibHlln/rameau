module mod_forecast_parameters
    use mod_forecast_correction

    type :: forecast_parameters
        type(forecast_correction) :: groundwater
        type(forecast_correction) :: river
    end type
end module
