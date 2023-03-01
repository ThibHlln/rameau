program main
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit

    use mod_simulation
    use mod_tomlconfig
    use mod_inputs_control
    use mod_outputs_control
    use mod_opti_control
    use mod_config, only : maxit

    implicit none

    integer :: ilength
    integer :: ierr = 0

    character(len=1024) :: file_toml

    type(Simulation) :: sim

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr /= 0) then
        error stop
    end if

    call config_open(file_toml)
    call config_read_root()
    call config_read_files()
    call config_read_dates()

    call basin_tree%initialize(file_tree)
    call basin_tree%config_basin()

    call config_read_basins()

    call init_inputs()
    call init_outputs()

    ! Initialization of the simulation object
    call sim%init(rainfall, pet, basin_tree)
    if (allocated(riverpumping%data)) then
        sim%riverpumping = riverpumping
    endif

    ! Optimization
    if (maxit > 0) then
        call optimize(sim)
    endif

    call sim%run()
    block
        real :: na(basin_tree%nbasin)
        na = nash(riverobs%data, riverflow%data, -2)
        print*, na
    end block

    call write_outputs()

end program
