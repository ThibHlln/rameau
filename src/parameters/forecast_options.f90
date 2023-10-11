module mod_forecast_options
    use datetime_module
    use mod_files
    use mod_input_format

    implicit none

    type :: forecast_options
        logical :: forecast
        type(datetime) :: emission_date
        type(timedelta) :: scope
        integer, allocatable :: year_members(:)
        type(input_format) :: input_fmt
        type(files) :: files
        character(len=:), allocatable :: correction
    end type
end module