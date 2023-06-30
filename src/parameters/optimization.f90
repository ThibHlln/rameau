module mod_optimization
    use datetime_module
    use mod_output_format

    type :: optimization
        type(datetime) :: starting_date
        type(datetime) :: ending_date
        integer :: cycles
        character(len=:), allocatable :: transformation
        character(len=:), allocatable :: selected_basins
        integer :: maxit
        character(len=:), allocatable :: objective_function
        type(output_format) :: output_fmt
    end type
end module mod_optimization