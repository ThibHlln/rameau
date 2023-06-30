module mod_input_format
    use datetime_module

    type :: input_format
        logical :: meteo_files
        type(datetime) :: starting_date
        type(timedelta) :: tstep
    end type
end module mod_input_format