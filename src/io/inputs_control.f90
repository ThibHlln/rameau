module mod_inputs_control
    use iso_fortran_env, only : stderr => error_unit

    use datetime_module

    use serde_error
    use mod_io
    use mod_tree
    use mod_files
    use mod_input
    use mod_multiple_inputs
    use mod_common_record

    implicit none

    class(input), allocatable :: rainfall
    class(input), allocatable :: pet
    class(input), allocatable :: snow
    class(input), allocatable :: temperature
    type(input) :: riverobs
    type(input) :: riverpumping
    type(input) :: groundwaterobs
    type(input) :: groundwaterpumping

    type :: input_control
        integer :: nbasin
        type(datetime) :: starting_date
        integer :: dt
    contains
        procedure :: init => init_inputs
        procedure :: read_input
    end type

contains

    subroutine init_inputs(self, com, basin_tree, error)
        class(input_control), intent(inout) :: self
        type(common_record), intent(in) :: com
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error

        self%nbasin = basin_tree%nbasin
        self%starting_date = com%starting_date
        self%dt = com%tstep%total_seconds()

        if (allocated(rainfall)) deallocate(rainfall)
        if (allocated(pet)) deallocate(pet)
        if (allocated(snow)) deallocate(snow)
        if (allocated(temperature)) deallocate(temperature)
        if (com%meteo_files) then
            allocate(multiple_inputs::rainfall)
            allocate(multiple_inputs::pet)
            allocate(multiple_inputs::snow)
            allocate(multiple_inputs::temperature)
        else
            allocate(input::rainfall)
            allocate(input::pet)
            allocate(input::snow)
            allocate(input::temperature)
        endif

        call rainfall%initialize( &
            com%filenames%rainfall, &
            self%nbasin, &
            self%starting_date, &
            self%dt, &
            error &
        )
        if (allocated(error)) return
        call rainfall%read_data(error)
        if (allocated(error)) return
        call apply_weights(rainfall%data, basin_tree, error)
        if (allocated(error)) return

        call self%read_input(pet, com%filenames%pet, error)
        if (allocated(error)) return
        call apply_weights(pet%data, basin_tree, error)
        if (allocated(error)) return

        if (com%filenames%snow /= "") then
            call self%read_input(snow, com%filenames%snow, error)
            if (allocated(error)) return
            call apply_weights(snow%data, basin_tree, error)
            if (allocated(error)) return
        endif

        if (com%filenames%temperature /= "") then
            call self%read_input(temperature, com%filenames%temperature, error)
            if (allocated(error)) return
            call apply_weights(temperature%data, basin_tree, error)
            if (allocated(error)) return
        endif

        if (com%filenames%riverobs /= "") then
            call self%read_input(riverobs, com%filenames%riverobs, error)
            if (allocated(error)) return
        endif

        if (com%filenames%riverpumping /= "") then
            call self%read_input(riverpumping, com%filenames%riverpumping, error)
            if (allocated(error)) return
        endif

        if (com%filenames%groundwaterobs /= "") then
            call self%read_input(groundwaterobs, com%filenames%groundwaterobs, error)
            if (allocated(error)) return
            groundwaterobs%nodata = 9999.
        endif

        if (com%filenames%groundwaterpumping /= "") then
            call self%read_input(groundwaterpumping, com%filenames%groundwaterpumping, error)
            if (allocated(error)) return
        endif
    end subroutine init_inputs

    subroutine read_input(self, myinput, file, error)
        class(input_control), intent(inout) :: self
        class(input), intent(inout) :: myinput
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        call myinput%initialize( &
            file, self%nbasin, self%starting_date, self%dt, error &
        )
        if (allocated(error)) return
        call myinput%read_data(error)
        if (allocated(error)) return
        call check_timesteps(myinput, error)
        if (allocated(error)) return
    end subroutine

    subroutine check_timesteps(field, error)
        class(input), intent(in) :: field
        type(error_type), allocatable, intent(out) :: error

        logical, allocatable :: mask(:)
        character(len=256) :: label

        allocate(mask(rainfall%ntimesteps))

        write(label, *) 'Error: dates between ', &
            rainfall%file, ' and ', field%file, ' are inconsistent'

        if (size(rainfall%dates(:)) /= size(field%dates(:))) then
            call fatal_error(error, trim(label))
            return
        endif

        mask(:) = .false.
        where(rainfall%dates(:) /= field%dates(:)) mask(:) = .true.
        if (any(mask)) then
            call fatal_error(error, trim(label))
            return
        endif

    end subroutine check_timesteps

    subroutine apply_weights(arr, basin_tree, error)
        real, intent(inout) :: arr(:, :)
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error

        real, allocatable :: arr_corr(:)
        integer :: i, j
        character(len=1024) :: message

        allocate(arr_corr(size(arr, dim=2)))

        do i = 1, size(arr, dim=1)
            do j = 1, size(arr, dim=2)
                if ( &
                    (size(basin_tree%basins(j)%meteo%zones) > size(arr, dim=2)) .or. &
                    (maxval(basin_tree%basins(j)%meteo%zones) > size(arr, dim=2)) .or. &
                    (minval(basin_tree%basins(j)%meteo%zones) < 1)) then
                        write(message, "(A, I0)") "Error: error in meteo.columns for basin ", j
                        call fatal_error(error, trim(message))
                        return
                endif
                if ( &
                    (size(basin_tree%basins(j)%meteo%weights) > size(arr, dim=2)) .or. &
                    (maxval(basin_tree%basins(j)%meteo%weights) > size(arr, dim=2)) .or. &
                    (minval(basin_tree%basins(j)%meteo%weights) < 1)) then
                        write(message, "(A, I0)") "Error: error in meteo.weights for basin ", j
                        call fatal_error(error, trim(message))
                        return
                endif
                arr_corr(j) = sum(arr(i, basin_tree%basins(j)%meteo%zones) * &
                    basin_tree%basins(j)%meteo%weights) / &
                    sum(basin_tree%basins(j)%meteo%weights)
            enddo
            arr(i, :) = arr_corr(:)
        enddo
    end subroutine

end module mod_inputs_control