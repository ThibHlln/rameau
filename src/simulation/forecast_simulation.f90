module mod_forecast_simulation
    use mod_opti_simulation
    use mod_forecast_output_control

    implicit none

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_control) :: fcast_outputc
    end type
end module