module mod_inputs_control
    use iso_fortran_env, only : stderr => error_unit

    use mod_io

    use mod_input
    use mod_multiple_inputs

    use mod_config
    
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

        call read_input(pet, file_pet, basin_tree%nbasin - basin_tree%nconfl)

        call apply_weights(rainfall%data)
        call apply_weights(pet%data)

        call read_input(riverobs, file_riverobs, basin_tree%nbasin)
        call read_input(riverpumping, file_riverpumping, basin_tree%nbasin)

        allocate(deltat(rainfall%ntimesteps))
        deltat(:rainfall%ntimesteps - 1) = rainfall%dates(2:) - rainfall%dates(:rainfall%ntimesteps-1)
        deltat(rainfall%ntimesteps) = deltat(rainfall%ntimesteps - 1)
    end subroutine init_inputs

    subroutine read_input(myinput, file, nbas)
        class(Input), intent(inout) :: myinput
        character(len=*), intent(in) :: file
        integer, intent(in) :: nbas

        if (file /= "") then
            call myinput%initialize( &
                file, &
                nbas, &
                starting_date, &
                constant_deltat &
            )
            call myinput%read_data()
            call check_timesteps(myinput)
        endif
    end subroutine

    subroutine apply_weights(arr)
        real, intent(inout) :: arr(:, :)

        real, allocatable :: arr_corr(:)
        integer :: i, j

        allocate(arr_corr(size(arr, dim=2)))
        do i = 1, size(arr, dim=1)
            do j = 1, size(arr, dim=2)
                arr_corr(j) = sum(arr(i, basin_tree%basins(j)%zones) * &
                    basin_tree%basins(j)%weights) / sum(basin_tree%basins(j)%weights)
            enddo
            arr(i, :) = arr_corr(:)
        enddo
    end subroutine

    subroutine check_timesteps(field)
        class(Input), intent(in) :: field

        logical, allocatable :: mask(:)
        character(len=256) :: label

        allocate(mask(rainfall%ntimesteps))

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

    end subroutine check_timesteps

end module mod_inputs_control