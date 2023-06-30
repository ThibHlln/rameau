module mod_forecast
    use datetime_module
    use mod_files
    use mod_input_format

    implicit none

    type :: forecast
        logical :: forecast
        type(datetime) :: emission_date
        type(timedelta) :: scope
        integer, allocatable :: year_members(:)
        logical :: riverflow
        logical :: groundwater
        type(input_format) :: input_fmt
        type(files) :: files
    end type
end module mod_forecast