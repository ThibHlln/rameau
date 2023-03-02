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

    real, allocatable :: dt(:)
    integer :: i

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

    if (maxit > 0) then
        if (.not. allocated(riverobs%data)) then
            write(stderr, *) "Error: observations needed for optimization."
            error stop
        endif

        if (any(basin_tree%basins(:)%area%opti == 1)) then
            allocate(dt(size(deltat)))
            dt = deltat%total_seconds()
            if (.not. all(deltat%total_seconds() == dt)) then
                write(stderr, *) ("Error: area optimisation through regression &
                                   is not possible with variable timesteps")
                error stop
            endif
        endif

        do i = 1, basin_tree%nbasin
            if (basin_tree%basins(i)%area%opti == 1) then
                if (all(riverobs%data(:, i) == riverobs%nodata)) then
                    write(stderr, *) "Error: area optimisation required but no river observations"
                    error stop
                endif
            endif
        enddo
    endif

    if (allocated(riverpumping%data)) then
        sim%riverpumping = riverpumping
    else
        basin_tree%basins(:)%rivpumping_reservoir%coefficient%opti = 0
        basin_tree%basins(:)%rivpumping_reservoir%halflife_fall%time%opti = 0
        basin_tree%basins(:)%rivpumping_reservoir%halflife_rise%time%opti = 0
    endif

    call sim%init(rainfall, pet, basin_tree)

    ! Optimization
    if (maxit > 0) then
        call optimize(sim)
    endif

    call sim%run(0)

    block
        real, allocatable :: na(:)
        allocate(na(basin_tree%nbasin))
        na = nash(riverobs%data, riverflow%data, -2)
        print*, na
    end block

    call write_outputs()

end program
