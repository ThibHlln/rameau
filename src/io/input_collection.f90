module mod_input_collection
    use kind_parameter, only: i4, i8
    use serde_error
    use mod_tree
    use mod_input
    use mod_files
    use mod_input_format
    use mod_multiple_inputs

    implicit none

    type :: input_collection
        integer :: nwatershed
        type(files) :: filenames
        type(input_format) :: fmt
        class(input), allocatable :: rainfall
        class(input), allocatable :: pet
        class(input), allocatable :: snow
        class(input), allocatable :: temperature
        type(input) :: riverobs
        type(input) :: riverpumping
        type(input) :: groundwaterobs
        type(input) :: groundwaterpumping
        integer, allocatable :: deltat(:)
        type(error_type), allocatable :: error
    contains
        procedure :: init => init_input_collection
        procedure, private :: allocate_meteo_input
        procedure :: allocate_all_meteo_inputs
        procedure :: set_deltat
        procedure :: read_meteo_from_files
        procedure :: read_observation_from_files
        procedure :: read_input_from_file
        procedure :: check_required_field
        procedure, private :: check_size
        procedure :: check_meteo_size
        procedure :: check_observation_size
        procedure :: apply_meteo_weights
    end type

    interface operator(+)
        module procedure :: add
    end interface operator(+)

contains

    type(input_collection) function add(t1, t2) result(pos)
        type(input_collection), intent(in) :: t1, t2

        integer :: s1, s2

        pos%nwatershed = t1%nwatershed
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
        s1 = size(t1%deltat)
        s2 = size(t2%deltat)
        allocate(pos%deltat(s1 + s2))
        pos%deltat(1:s1) = t1%deltat(:)
        pos%deltat(s1 + 1:s1 + s2) = t2%deltat(:)
    end function

    subroutine init_input_collection(self, input_fmt)
        class(input_collection), intent(inout) :: self
        type(input_format), intent(in) :: input_fmt

        self%fmt = input_fmt

        call self%allocate_all_meteo_inputs()
    end subroutine

    subroutine allocate_all_meteo_inputs(self)
        class(input_collection), intent(inout) :: self

        call self%allocate_meteo_input(self%rainfall)
        call self%allocate_meteo_input(self%pet)
        call self%allocate_meteo_input(self%snow)
        call self%allocate_meteo_input(self%temperature)
    end subroutine

    subroutine allocate_meteo_input(self, field)
        class(input_collection), intent(inout) :: self
        class(input), allocatable, intent(inout) :: field

        if (allocated(field)) deallocate(field)

        if (self%fmt%meteo_files) then
            allocate(multiple_inputs::field)
        else
            allocate(input::field)
        endif
    end subroutine

    subroutine read_meteo_from_files(self, filenames, error)
        class(input_collection), intent(inout) :: self
        type(files), intent(in) :: filenames
        type(error_type), allocatable, intent(out) :: error
        
        if (filenames%rainfall /= "") then
            call self%read_input_from_file( &
                self%rainfall, filenames%rainfall, error &
            )
            if (allocated(error)) return
        endif

        if (filenames%pet /= "") then
            call self%read_input_from_file( &
                self%pet, filenames%pet, error &
            )
            if (allocated(error)) return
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
    end subroutine

    subroutine check_required_field(self, error)
        class(input_collection), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        if (.not. allocated(self%rainfall%data)) then
            call fatal_error(error, "Rainfall required.")
            return
        endif

        if (.not. allocated(self%pet%data)) then
            call fatal_error(error, "PET required.")
            return
        endif
    end subroutine

    subroutine check_meteo_size(self, error)
        class(input_collection), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        if (allocated(self%pet)) then
            if (allocated(self%pet%data)) then
                call self%check_size(self%pet, error)
                if (allocated(error)) return
            endif
        endif

        if (allocated(self%snow)) then
            if (allocated(self%snow%data)) then
                call self%check_size(self%snow, error)
                if (allocated(error)) return
            endif
        endif

        if (allocated(self%temperature)) then
            if (allocated(self%temperature%data)) then
                call self%check_size(self%temperature, error)
                if (allocated(error)) return
            endif
        endif
    end subroutine

    subroutine check_observation_size(self, error)
        class(input_collection), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        if (allocated(self%riverobs%data)) then
            call self%check_size(self%riverobs, error)
            if (allocated(error)) return
        endif

        if (allocated(self%riverpumping%data)) then
            call self%check_size(self%riverpumping, error)
            if (allocated(error)) return
        endif

        if (allocated(self%groundwaterobs%data)) then
            call self%check_size(self%groundwaterobs, error)
            if (allocated(error)) return
        endif

        if (allocated(self%groundwaterpumping%data)) then
            call self%check_size(self%groundwaterpumping, error)
            if (allocated(error)) return
        endif
    end subroutine

    subroutine read_observation_from_files(self, filenames, error)
        class(input_collection), intent(inout) :: self
        type(files), intent(in) :: filenames
        type(error_type), allocatable, intent(out) :: error

        if (filenames%riverobs /= "") then
            call self%read_input_from_file( &
                self%riverobs, filenames%riverobs, error &
            )
            if (allocated(error)) return
            self%riverobs%nodata = -2.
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

    subroutine read_input_from_file(self, myinput, file, error)
        class(input_collection), intent(inout) :: self
        class(input), intent(inout) :: myinput
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        call myinput%init( &
            self%fmt%starting_date, &
            self%fmt%tstep%delta_sec &
        )
        call myinput%allocate_from_file(file, error)
        if (allocated(error)) return
        call myinput%read_data(file, error)
        if (allocated(error)) return
    end subroutine read_input_from_file

    subroutine set_deltat(self)
        class(input_collection), intent(inout) :: self

        integer :: ntimestep
        integer(kind=i8), allocatable :: d(:)

        ntimestep = self%rainfall%ntimestep
        if (allocated(self%deltat)) deallocate(self%deltat)
        allocate(self%deltat(ntimestep))
        allocate(d(ntimestep - 1))
        d = self%rainfall%dates(2:)%date_sec - self%rainfall%dates(:ntimestep-1)%date_sec
        self%deltat(:ntimestep - 1) = int(d, i4)
        self%deltat(ntimestep) = self%deltat(ntimestep - 1)
    end subroutine

    subroutine check_size(self, field, error)
        class(input_collection), intent(inout) :: self
        class(input), intent(in) :: field
        type(error_type), allocatable, intent(out) :: error

        logical, allocatable :: mask(:)
        character(len=256) :: label

        allocate(mask(self%rainfall%ntimestep))

        write(label, *) 'Inconsistent dates between meteorological inputs.'

        if (size(self%rainfall%dates) /= size(field%dates)) then
            call fatal_error(error, trim(label))
            return
        endif

        mask(:) = .false.
        where(self%rainfall%dates%date_sec /= field%dates%date_sec) mask = .true.
        if (any(mask)) then
            call fatal_error(error, trim(label))
            return
        endif
    end subroutine check_size

    subroutine apply_meteo_weights(self, watershed_tree, error)
        class(input_collection), intent(inout) :: self
        type(tree), intent(in) :: watershed_tree
        type(error_type), allocatable, intent(out) :: error

        type(input) :: my_input
        
        call my_input%allocate_from_integer( &
            self%rainfall%ntimestep, watershed_tree%nwatershed &
        )
        my_input%dates(:) = self%rainfall%dates
        my_input%ntimestep = self%rainfall%ntimestep
        my_input%nwatershed = self%rainfall%nwatershed
        if (allocated(self%rainfall)) then
            if (allocated(self%rainfall%data)) then
                call apply_weights(self%rainfall%data, watershed_tree, my_input, error)
                if (allocated(error)) return
                self%rainfall = my_input
            endif
        endif

        if (allocated(self%pet)) then
            if (allocated(self%pet%data)) then
                call apply_weights(self%pet%data, watershed_tree, my_input, error)
                if (allocated(error)) return
                self%pet = my_input
            endif
        endif

        if (allocated(self%temperature)) then
            if (allocated(self%temperature%data)) then
                call apply_weights(self%temperature%data, watershed_tree, my_input, error)
                if (allocated(error)) return
                self%temperature = my_input
            endif
        endif

        if (allocated(self%snow)) then
            if (allocated(self%snow%data)) then
                call apply_weights(self%snow%data, watershed_tree, my_input, error)
                if (allocated(error)) return
                self%snow = my_input
            endif
        endif
    end subroutine apply_meteo_weights

    subroutine apply_weights(arr, watershed_tree, my_input, error)
        real, intent(in) :: arr(:, :)
        type(tree), intent(in) :: watershed_tree
        type(input), intent(inout) :: my_input
        type(error_type), allocatable, intent(out) :: error

        real, allocatable :: arr_corr(:)
        integer :: i, j
        character(len=1024) :: message

        allocate(arr_corr(watershed_tree%nwatershed))

        do i = 1, size(arr, dim=1)
            arr_corr(:) = 0.0
            do j = 1, watershed_tree%nwatershed
                if ( &
                    (size(watershed_tree%watersheds(j)%meteo%zones) > size(arr, dim=2)) .or. &
                    (maxval(watershed_tree%watersheds(j)%meteo%zones) > size(arr, dim=2)) .or. &
                    (minval(watershed_tree%watersheds(j)%meteo%zones) < 1)) then
                        write(message, "(A, I0)") "Error in meteo.zones for watershed ", j
                        call fatal_error(error, trim(message))
                        return
                endif
                if (size(watershed_tree%watersheds(j)%meteo%weights) /= size(watershed_tree%watersheds(j)%meteo%zones)) then
                        write(message, "(A, I0)") "Error in meteo.weights for watershed ", j
                        call fatal_error(error, trim(message))
                        return
                endif
                arr_corr(j) = sum(arr(i, watershed_tree%watersheds(j)%meteo%zones) * &
                    watershed_tree%watersheds(j)%meteo%weights) / &
                    sum(watershed_tree%watersheds(j)%meteo%weights)
            enddo
            my_input%data(i, :) = arr_corr(:)
        enddo
    end subroutine apply_weights

end module mod_input_collection