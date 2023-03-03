module mod_config
    use datetime_module

    use mod_input
    use mod_output
    use mod_basin_tree
    use mod_parameter
    use mod_opti_date

    character(len=:), allocatable :: name
    logical :: meteo_files = .false.
    integer :: maxit = 0

    character(len=:), allocatable :: file_rainfall
    character(len=:), allocatable :: file_pet
    character(len=:), allocatable :: file_tree
    character(len=:), allocatable :: file_riverobs
    character(len=:), allocatable :: file_riverpumping

    type(datetime), public :: starting_date
    integer, public :: constant_deltat
    type(timedelta), allocatable :: deltat(:)
    
    type(OptiDate), public :: opti_starting_date
    type(OptiDate), public :: opti_ending_date
    integer, public :: opti_starting_cycle
    character(len=:), allocatable, public :: opti_river_trans
    character(len=:), allocatable, public :: opti_sel_basin

    class(Input), allocatable :: rainfall
    class(Input), allocatable :: pet
    type(Input) :: riverobs
    type(Input) :: riverpumping

    type(Output) :: total_runoff
    type(Output) :: aet
    type(Output) :: upet

    type(Output) :: runoff
    type(Output) :: seepage

    type(Output) :: riverflow
    type(Output) :: riverflow_local

    type(BasinTree) :: basin_tree

end module mod_config