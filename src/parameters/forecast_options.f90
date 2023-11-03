module mod_forecast_options
    use datetime_module
    use mod_files
    use mod_input_format
    use mod_input_control

    implicit none

    type :: forecast_options
        logical :: forecast
        type(datetime) :: emission_date
        type(datetime) :: pumping_date
        type(timedelta) :: scope
        integer, allocatable :: year_members(:)
        character(len=:), allocatable :: correction
        type(input_control) :: inputc
        logical :: quantiles_output = .false.
        integer, allocatable :: quantiles(:)
        logical :: norain
    end type
end module