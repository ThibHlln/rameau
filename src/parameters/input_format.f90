module mod_input_format
    use mod_my_date
    use mod_my_timedelta

    type :: input_format
        logical :: meteo_files = .false.
        type(my_date) :: starting_date
        type(my_timedelta) :: tstep
    end type
end module mod_input_format