module mod_input_control
    use datetime_module, only: datetime

    use serde_error
    use mod_tree
    use mod_input
    use mod_files
    use mod_input_format
    use mod_multiple_inputs

    implicit none

    type :: input_control
        integer :: nbasin
        type(datetime) :: starting_date
        integer :: dt
        logical :: meteo_files
        class(input), allocatable :: rainfall
        class(input), allocatable :: pet
        class(input), allocatable :: snow
        class(input), allocatable :: temperature
        type(input) :: riverobs
        type(input) :: riverpumping
        type(input) :: groundwaterobs
        type(input) :: groundwaterpumping
    contains
        procedure :: init => init_inputs
        procedure :: allocate_meteo_input
        procedure :: allocate_all_meteo_inputs
        procedure :: set_rainfall
        procedure :: set_pet
        procedure :: set_temperature
        procedure :: set_snow
        procedure :: set_riverobs
        procedure :: set_riverpumping
        procedure :: set_groundwaterobs
        procedure :: set_groundwaterpumping
        procedure :: read_meteo_from_files
        procedure :: read_observation_from_files
        procedure :: read_input_from_file
        procedure, private :: read_array
        procedure :: check_timesteps
        procedure :: apply_meteo_weights
    end type

    interface operator(+)
        module procedure :: add
    end interface operator(+)

contains

    type(input_control) function add(t1, t2) result(pos)
        type(input_control), intent(in) :: t1, t2

        pos%nbasin = t1%nbasin
        allocate(input::pos%rainfall)
        pos%rainfall = t1%rainfall + t2%rainfall
        allocate(input::pos%pet)
        pos%pet = t1%pet + t2%pet
        allocate(input::pos%snow)
        if (allocated(t1%snow%data) .and. allocated(t2%snow%data)) then
            pos%snow = t1%snow + t2%snow
        endif
        allocate(input::pos%temperature)
        if (allocated(t1%temperature%data) .and. &
            allocated(t2%temperature%data)) then
            pos%temperature = t1%temperature + t2%temperature
        endif
        if (allocated(t1%riverobs%data) .and. &
            allocated(t2%riverobs%data)) then
            pos%riverobs = t1%riverobs + t2%riverobs
        endif
        if (allocated(t1%groundwaterobs%data) .and. &
            allocated(t2%groundwaterobs%data)) then
            pos%groundwaterobs = t1%groundwaterobs + t2%groundwaterobs
        endif
        if (allocated(t1%riverpumping%data) .and. &
            allocated(t2%riverpumping%data)) then
            pos%riverpumping = t1%riverpumping + t2%riverpumping
        endif
        if (allocated(t1%groundwaterpumping%data) .and. &
            allocated(t2%groundwaterpumping%data)) then
            pos%groundwaterpumping = t1%groundwaterpumping + &
                t2%groundwaterpumping
        endif
    end function

    subroutine init_inputs(self, input_fmt, nbasin)
        class(input_control), intent(inout) :: self
        type(input_format), intent(in) :: input_fmt
        integer, intent(in) :: nbasin

        self%nbasin = nbasin
        self%starting_date = input_fmt%starting_date
        self%dt = int(input_fmt%tstep%total_seconds())
        self%meteo_files = input_fmt%meteo_files
    end subroutine init_inputs

    subroutine allocate_meteo_input(self, field)
        class(input_control), intent(inout) :: self
        class(input), allocatable, intent(inout) :: field

        if (allocated(field)) deallocate(field)

        if (self%meteo_files) then
            allocate(multiple_inputs::field)
        else
            allocate(input::field)
        endif
    end subroutine allocate_meteo_input

    subroutine allocate_all_meteo_inputs(self)
        class(input_control), intent(inout) :: self

        call self%allocate_meteo_input(self%rainfall)
        call self%allocate_meteo_input(self%pet)
        call self%allocate_meteo_input(self%snow)
        call self%allocate_meteo_input(self%temperature)
    end subroutine

    subroutine set_rainfall(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%rainfall, dates, values, error, .false.)
        if (allocated(error)) return
    end subroutine

    subroutine set_pet(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%pet, dates, values, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_snow(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%snow, dates, values, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_temperature(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%temperature, dates, values, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_riverobs(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%riverobs, dates, values, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_riverpumping(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%riverpumping, dates, values, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_groundwaterobs(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%groundwaterobs, dates, values, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_groundwaterpumping(self, dates, values, error)
        class(input_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error

        call self%read_array(self%groundwaterpumping, dates, values, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_meteo_from_files(self, filenames, error)
        class(input_control), intent(inout) :: self
        type(files), intent(in) :: filenames
        type(error_type), allocatable, intent(out) :: error

        call self%allocate_all_meteo_inputs()
        
        if (filenames%rainfall /= "") then
            call self%read_input_from_file( &
                self%rainfall, filenames%rainfall, error, .false. &
            )
            if (allocated(error)) return
        else
            call fatal_error(error, "Error: rainfall data required")
            return
        endif

        if (filenames%pet /= "") then
            call self%read_input_from_file( &
                self%pet, filenames%pet, error &
            )
            if (allocated(error)) return
        else
            call fatal_error(error, "Error: potential evapotranspiration data required")
            return
        endif

        if (filenames%snow /= "") then
            call self%read_input_from_file( &
                self%snow, filenames%snow, error &
            )
            if (allocated(error)) return
        endif

        if (filenames%temperature /= "") then
            call self%read_input_from_file( &
                self%temperature, filenames%temperature, error &
            )
            if (allocated(error)) return
        endif
    end subroutine read_meteo_from_files

    subroutine read_observation_from_files(self, filenames, error)
        class(input_control), intent(inout) :: self
        type(files), intent(in) :: filenames
        type(error_type), allocatable, intent(out) :: error

        if (filenames%riverobs /= "") then
            call self%read_input_from_file( &
                self%riverobs, filenames%riverobs, error &
            )
            if (allocated(error)) return
        endif

        if (filenames%riverpumping /= "") then
            call self%read_input_from_file( &
                self%riverpumping, filenames%riverpumping, error &
            )
            if (allocated(error)) return
        endif

        if (filenames%groundwaterobs /= "") then
            call self%read_input_from_file( &
                self%groundwaterobs, filenames%groundwaterobs, error &
            )
            if (allocated(error)) return
            self%groundwaterobs%nodata = 9999.
        endif

        if (filenames%groundwaterpumping /= "") then
            call self%read_input_from_file( &
                self%groundwaterpumping, filenames%groundwaterpumping, error &
            )
            if (allocated(error)) return
        endif
    end subroutine read_observation_from_files

    subroutine read_input_from_file(self, myinput, file, error, check)
        class(input_control), intent(inout) :: self
        class(input), intent(inout) :: myinput
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error
        logical, optional, intent(in) :: check

        logical :: lcheck
        
        lcheck = .true.
        if (present(check)) lcheck = check

        call myinput%initialize(self%nbasin, self%starting_date, self%dt)
        call myinput%allocate_from_file(file, error)
        if (allocated(error)) return
        call myinput%read_data(file, error)
        if (allocated(error)) return
        if (lcheck) then
            call self%check_timesteps(myinput, error)
            if (allocated(error)) return
        endif
    end subroutine read_input_from_file

    subroutine read_array(self, field, dates, values, error, check)
        class(input_control), intent(inout) :: self
        class(input), intent(inout) :: field
        type(datetime), intent(in) :: dates(:)
        real, intent(in) :: values(:, :)
        type(error_type), allocatable, intent(out) :: error
        logical, optional, intent(in) :: check

        logical :: lcheck
        
        lcheck = .true.
        if (present(check)) lcheck = check

        call field%initialize(self%nbasin, self%starting_date, self%dt)
        call field%allocate_from_integer(size(dates))

        self%rainfall%data(:, :) = values
        self%rainfall%dates(:) = dates

        if (lcheck) then
            call self%check_timesteps(self%pet, error)
            if (allocated(error)) return
        endif
    end subroutine read_array

    subroutine check_timesteps(self, field, error)
        class(input_control), intent(inout) :: self
        class(input), intent(in) :: field
        type(error_type), allocatable, intent(out) :: error

        logical, allocatable :: mask(:)
        character(len=256) :: label

        allocate(mask(self%rainfall%ntimestep))

        write(label, *) 'Inconsistent dates between meteorological inputs.'

        if (size(self%rainfall%dates(:)) /= size(field%dates(:))) then
            call fatal_error(error, trim(label))
            return
        endif

        mask(:) = .false.
        where(self%rainfall%dates(:) /= field%dates(:)) mask(:) = .true.
        if (any(mask)) then
            call fatal_error(error, trim(label))
            return
        endif

    end subroutine check_timesteps

    subroutine apply_meteo_weights(self, basin_tree, error)
        class(input_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error
        
        if (allocated(self%rainfall)) then
            call apply_weights(self%rainfall%data, basin_tree, error)
            if (allocated(error)) return
        endif

        if (allocated(self%pet)) then
            call apply_weights(self%pet%data, basin_tree, error)
            if (allocated(error)) return
        endif

        if (allocated(self%temperature)) then
            call apply_weights(self%temperature%data, basin_tree, error)
            if (allocated(error)) return
        endif

        if (allocated(self%snow)) then
            call apply_weights(self%snow%data, basin_tree, error)
            if (allocated(error)) return
        endif
    end subroutine apply_meteo_weights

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
    end subroutine apply_weights

end module mod_input_control