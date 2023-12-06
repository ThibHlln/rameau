module mod_optimization_options
    use mod_output_format
    use mod_my_date

    type :: optimization_options
        type(my_date) :: starting_date 
        type(my_date) :: ending_date
        character(len=:), allocatable :: transformation
        character(len=:), allocatable :: selected_basins
        integer :: maxit
        character(len=:), allocatable :: objective_function
    end type
end module mod_optimization_options