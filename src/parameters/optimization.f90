module mod_optimization
    use datetime_module
    use tomlf, only : toml_datetime

    type :: optimization
        type(datetime) :: starting_date
        type(datetime) :: ending_date
        integer :: cycles
        character(len=:), allocatable :: transformation
        character(len=:), allocatable :: selected_basins
        integer :: maxit
    end type
end module mod_optimization