module mod_forecast_simulation
    use mod_opti_simulation
    use mod_forecast_output_collection
    use mod_forecast_settings

    implicit none

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_collection) :: fcast_outputc
        type(forecast_settings) :: fcast
    end type
end module