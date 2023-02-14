module mod_inputs_control
    use iso_fortran_env, only : stderr => error_unit

    use mod_input
    use mod_multiple_inputs
    use mod_io
    use mod_simulation
    
    implicit none

contains

    subroutine initialize_inputs_data()
        if (meteo_files) then
            allocate(MultipleInputs::rainfall)
            allocate(MultipleInputs::pet)
        else
            allocate(Input::rainfall)
            allocate(Input::pet)
        endif
        rainfall%file = file_rainfall
        pet%file = file_pet
        call rainfall%read_data(basin_tree)
        call pet%read_data(basin_tree)
        call check_input_timesteps(pet)
        allocate(deltat(rainfall%ntimesteps))
        deltat(:rainfall%ntimesteps - 1) = rainfall%dates(2:) - rainfall%dates(:rainfall%ntimesteps-1)
        deltat(rainfall%ntimesteps) = deltat(rainfall%ntimesteps - 1)

    end subroutine initialize_inputs_data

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