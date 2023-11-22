module mod_forecast_options
    use mod_files
    use mod_input_format
    use mod_my_date
    use mod_my_timedelta
    use mod_input_control

    implicit none

    type :: forecast_options
        logical :: forecast
        type(my_date) :: emission_date
        type(my_date) :: pumping_date
        type(my_timedelta) :: scope
        integer, allocatable :: year_members(:)
        character(len=:), allocatable :: correction
        type(input_control) :: inputc
        logical :: quantiles_output = .false.
        integer, allocatable :: quantiles(:)
        logical :: norain
    end type
end module