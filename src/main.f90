program main
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit

    use mod_simulation
    use mod_tomlconfig
    use mod_inputs_control
    use mod_outputs_control

    implicit none

    integer :: i, j
    integer :: ilength
    integer :: ierr = 0

    character(len=1024) :: file_toml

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

    do i = 1, basin_tree%nbasin
        call basin_tree%basins(i)%concentration%init()
        call basin_tree%basins(i)%propagation%init()
    enddo

    ! Corrections of inputs
    call inputs_correction()

    ! Loop basin and time step
    do j = 1, basin_tree%nbasin
        if (.not. basin_tree%basins(j)%is_confluence) then
            associate(bas => basin_tree%basins(j))
            do i = 1, rainfall%ntimesteps
                call runoff_production(j, i)
                riverflow_local%data(i, j) = &
                    bas%concentration%delayed_flow(runoff%data(:, j), i)
            enddo
            riverflow_local%data(1:, j) = riverflow_local%data(1:, j) * &
                bas%area%value * 1e-3 / deltat%total_seconds() ! mm/timestep to m3/s
            where(riverflow_local%data(:, j) < bas%minimum_riverflow%value) &
                riverflow_local%data(:, j) =  bas%minimum_riverflow%value
            end associate
        endif
    enddo

    call riverflow_accumulation()

    call write_outputs()

end program

