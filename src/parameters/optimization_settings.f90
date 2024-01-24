module mod_optimization_settings
    use mod_output_format
    use mod_my_date

    type :: optimization_settings
        type(my_date) :: starting_date 
        type(my_date) :: ending_date
        character(len=:), allocatable :: transformation
        character(len=:), allocatable :: method
        integer :: maxit
        character(len=:), allocatable :: objective_function
        integer, allocatable :: selected_watersheds(:)
        logical :: verbose
    end type
end module mod_optimization_settings