module mod_forecast_settings
    use mod_files
    use mod_input_format
    use mod_my_date
    use mod_my_timedelta

    implicit none

    type :: forecast_settings
        logical :: forecast
        type(my_date) :: emission_date
        type(my_date) :: pumping_date
        type(my_timedelta) :: scope
        integer, allocatable :: year_members(:)
        character(len=:), allocatable :: correction
        logical :: quantiles_output = .false.
        integer, allocatable :: quantiles(:)
        logical :: norain = .false.
    end type
end module