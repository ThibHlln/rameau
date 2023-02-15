module mod_inputs_control
    use iso_fortran_env, only : stderr => error_unit

    use mod_io

    use mod_input
    use mod_multiple_inputs

    use mod_simulation
    
    implicit none

contains

    subroutine init_inputs()
        if (meteo_files) then
            allocate(MultipleInputs::rainfall)
            allocate(MultipleInputs::pet)
        else
            allocate(Input::rainfall)
            allocate(Input::pet)
        endif
        call rainfall%initialize( &
            file_rainfall, &
            basin_tree%nbasin - basin_tree%nconfl, &
            starting_date, &
            constant_deltat &
        )
        call rainfall%read_data()
        call pet%initialize( &
            file_pet, &
            basin_tree%nbasin - basin_tree%nconfl, &
            starting_date, &
            constant_deltat &
        )
        call pet%read_data()
        call check_input_timesteps(pet)
        allocate(deltat(rainfall%ntimesteps))
        deltat(:rainfall%ntimesteps - 1) = rainfall%dates(2:) - rainfall%dates(:rainfall%ntimesteps-1)
        deltat(rainfall%ntimesteps) = deltat(rainfall%ntimesteps - 1)
    end subroutine init_inputs

    subroutine check_input_timesteps(field)
        type(Input), intent(in) :: field
        logical :: mask(rainfall%ntimesteps)
        character(len=256) :: label

        write(label, *) 'Error: dates between ', &
            rainfall%file, ' and ', field%file, ' are inconsistent'

        if (size(rainfall%dates(:)) /= size(field%dates(:))) then
            write(stderr, *) trim(label)
            error stop
        endif

        mask(:) = .false.
        where(rainfall%dates(:) /= field%dates(:)) mask(:) = .true.
        if (any(mask)) then
            write(stderr, *) trim(label)
            error stop
        endif

    end subroutine check_input_timesteps

end module mod_inputs_control