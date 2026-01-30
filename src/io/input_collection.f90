! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
module mod_input_collection
    use stdlib_kinds, only : i4 => int32, i8 => int64
    use tomlf_error, only : toml_error, make_error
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
        type(input), allocatable :: gwinfluence(:)
        integer :: deltat
        type(toml_error), allocatable :: error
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
        procedure, private :: adjust_size
        procedure :: check_meteo_size
        procedure :: adjust_observation_size
        procedure :: apply_meteo_weights
        procedure :: check_watershed_size
        procedure, private, pass(this) :: add
        generic, public :: operator(+) => add
        procedure, private, pass(this) :: copy
        generic, public :: assignment(=) => copy
    end type
contains

    pure subroutine copy(this, that)
        class(input_collection), intent(inout) :: this
        class(input_collection), intent(in) :: that

        if (allocated(this%rainfall)) deallocate(this%rainfall)
        if (allocated(this%pet)) deallocate(this%pet)
        if (allocated(this%snow)) deallocate(this%snow)
        if (allocated(this%temperature)) deallocate(this%temperature)
        if (allocated(this%gwinfluence)) deallocate(this%gwinfluence)

        this%nwatershed = that%nwatershed
        this%filenames = that%filenames
        this%fmt = that%fmt
        if (allocated(that%rainfall)) then
            allocate(this%rainfall, source=that%rainfall)
            this%rainfall = that%rainfall 
        endif
        if (allocated(that%pet)) then 
            allocate(this%pet, source=that%pet)
            this%pet = that%pet
        endif
        if (allocated(that%snow)) then
            allocate(this%snow, source=that%snow)
            this%snow = that%snow
        endif
        if (allocated(that%temperature)) then
            allocate(this%temperature, source=that%temperature)
            this%temperature = that%temperature
        endif
        this%riverobs = that%riverobs
        this%riverpumping = that%riverpumping
        this%groundwaterobs = that%groundwaterobs
        this%groundwaterpumping = that%groundwaterpumping
        if (allocated(that%gwinfluence)) then
            allocate(this%gwinfluence, source=that%gwinfluence)
            this%gwinfluence = that%gwinfluence
        endif
        this%deltat = that%deltat
        if (allocated(that%error)) this%error = that%error
    end subroutine

    pure function add(this, that) result(pos)
        class(input_collection), intent(in) :: this, that

        type(input_collection) :: pos
        type(input) :: res

        integer :: i
        integer :: min_size

        pos%nwatershed = this%nwatershed
        allocate(input::pos%rainfall)
        pos%rainfall = this%rainfall + that%rainfall
        allocate(input::pos%pet)
        pos%pet = this%pet + that%pet
        allocate(input::pos%snow)
        if (allocated(this%snow%data) .and. allocated(that%snow%data)) then
            pos%snow = this%snow + that%snow
        endif
        allocate(input::pos%temperature)
        if (allocated(this%temperature%data) .and. &
            allocated(that%temperature%data)) then
            pos%temperature = this%temperature + that%temperature
        endif
        if (allocated(this%riverobs%data) .and. &
            allocated(that%riverobs%data)) then
            call add_obs(this%riverobs, that%riverobs, this%rainfall, &
                res)
            pos%riverobs = res
        endif
        if (allocated(this%groundwaterobs%data) .and. &
            allocated(that%groundwaterobs%data)) then
            call add_obs(this%groundwaterobs, that%groundwaterobs, &
                this%rainfall, res)
            pos%groundwaterobs = res
        endif
        if (allocated(this%riverpumping%data) .and. &
            allocated(that%riverpumping%data)) then
            call add_obs(this%riverpumping, that%riverpumping, &
                this%rainfall, res)
            pos%riverpumping = res
        endif
        if (allocated(this%groundwaterpumping%data) .and. &
            allocated(that%groundwaterpumping%data)) then
            call add_obs(this%groundwaterpumping, that%groundwaterpumping, &
                this%rainfall, res)
            pos%groundwaterpumping = res
        endif
        if (allocated(this%gwinfluence) .and. allocated(that%gwinfluence)) then
            min_size = min(size(this%gwinfluence), size(that%gwinfluence))
            allocate(pos%gwinfluence(min_size))
            do i = 1, min_size
                if (allocated(this%gwinfluence(i)%data) .and. &
                    allocated(that%gwinfluence(i)%data)) then
                    call add_obs(this%gwinfluence(i), that%gwinfluence(i), &
                        this%rainfall, res)
                    pos%gwinfluence(i) = res
                endif
            enddo
        endif
        pos%deltat = this%deltat
        pos%filenames = this%filenames
        pos%fmt = this%fmt
    end function

    pure subroutine add_obs(t1field, t2field, t1rainfall, res)
        type(input), intent(in) :: t1field
        type(input), intent(in) :: t2field
        type(input), intent(in) :: t1rainfall
        type(input), intent(inout) :: res

        integer :: n
        type(input) :: tmp

        associate( &
            nt2 => size(t2field%dates), &
            nr => size(t1rainfall%dates) &
        )
            n = size(t1field%dates) - nr
            ! Same dates for rainfall and first field
            if (n == 0) then
                res = t1field + t2field
            ! size(rainfall) + nt2 > size(tifield%dates)
            else if (n < nt2) then
                allocate(tmp%data(nr + nt2, size(t1field%data, dim=2)))
                allocate(tmp%dates(nr + nt2))
                tmp%nodata = t1field%nodata
                tmp%data = tmp%nodata

                tmp%data(1:nr + n, :) = t1field%data(1:nr + n, :)
                tmp%data(nr + n + 1:, :) = t2field%data(n + 1:, :)

                tmp%dates(1:nr + n) = t1field%dates(1:nr + n)
                tmp%dates(nr + n + 1:) = t2field%dates(n + 1:)

                tmp%ntimestep = size(tmp%dates)
                tmp%nwatershed = t1field%nwatershed
                res = tmp
            ! size(rainfall) + nt2 < size(tifield%dates)
            else if (n > nt2) then
                allocate(tmp%data(nr + nt2, size(t1field%data, dim=2)))
                allocate(tmp%dates(nr + nt2))
                tmp%nodata = t1field%nodata
                tmp%data = t1field%data(:nr + nt2, :)
                tmp%dates = t1field%dates(:nr + nt2)
                tmp%ntimestep = size(tmp%dates)
                tmp%nwatershed = t1field%nwatershed
                res = tmp
            else
                res = t1field
            endif
        end associate
    end subroutine

    subroutine init_input_collection(self, input_fmt, nwatershed)
        class(input_collection), intent(inout) :: self
        type(input_format), intent(in) :: input_fmt
        type(integer), intent(in) :: nwatershed

        self%fmt = input_fmt
        self%nwatershed = nwatershed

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
        type(toml_error), allocatable, intent(out) :: error
        
        if (trim(filenames%rainfall) /= "") then
            call self%read_input_from_file( &
                self%rainfall, filenames%rainfall, error &
            )
            if (allocated(error)) return
        endif

        if (trim(filenames%pet) /= "") then
            call self%read_input_from_file( &
                self%pet, filenames%pet, error &
            )
            if (allocated(error)) return
        endif

        if (trim(filenames%snow) /= "") then
            call self%read_input_from_file( &
                self%snow, filenames%snow, error &
            )
            if (allocated(error)) return
        endif

        if (trim(filenames%temperature) /= "") then
            call self%read_input_from_file( &
                self%temperature, filenames%temperature, error &
            )
            if (allocated(error)) return
        endif
    end subroutine

    subroutine check_required_field(self, error)
        class(input_collection), intent(inout) :: self
        type(toml_error), allocatable, intent(out) :: error

        if (.not. allocated(self%rainfall%data)) then
            call make_error(error, "Rainfall required.")
            return
        endif

        if (.not. allocated(self%pet%data)) then
            call make_error(error, "PET required.")
            return
        endif
    end subroutine

    subroutine check_meteo_size(self, error)
        class(input_collection), intent(inout) :: self
        type(toml_error), allocatable, intent(out) :: error

        if (allocated(self%pet)) then
            if (allocated(self%pet%data)) then
                call self%check_size(self%pet, error)
                if (allocated(error)) return
            endif
        endif

        if (allocated(self%snow)) then
            if (allocated(self%snow%data)) then
                if (size(self%snow%data) == 0) then
                    deallocate(self%snow%data)
                else
                    call self%check_size(self%snow, error)
                    if (allocated(error)) return
                endif
            endif
        endif

        if (allocated(self%temperature)) then
            if (allocated(self%temperature%data)) then
                if (size(self%temperature%data) == 0) then
                    deallocate(self%temperature%data)
                else
                    call self%check_size(self%temperature, error)
                    if (allocated(error)) return
                endif
            endif
        endif
    end subroutine

    subroutine adjust_observation_size(self)
        class(input_collection), intent(inout) :: self

        type(input) :: field
        integer :: i

        if (allocated(self%riverobs%data)) then
            if (size(self%riverobs%data) == 0) then
                deallocate(self%riverobs%data)
            else
                call self%adjust_size(self%riverobs, field)
                self%riverobs = field
            endif
        endif

        if (allocated(self%riverpumping%data)) then
            if (size(self%riverpumping%data) == 0) then
                deallocate(self%riverpumping%data)
            else
                call self%adjust_size(self%riverpumping, field)
                where(field%data == field%nodata) field%data = 0.0
                self%riverpumping = field
            endif
        endif

        if (allocated(self%groundwaterobs%data)) then
            if (size(self%groundwaterobs%data) == 0) then
                deallocate(self%groundwaterobs%data)
            else
                call self%adjust_size(self%groundwaterobs, field)
                self%groundwaterobs = field
            endif
        endif

        if (allocated(self%groundwaterpumping%data)) then
            if (size(self%groundwaterpumping%data) == 0) then
                deallocate(self%groundwaterpumping%data)
            else
                call self%adjust_size(self%groundwaterpumping, field)
                where(field%data == field%nodata) field%data = 0.0
                self%groundwaterpumping = field
            endif
        endif

        if (allocated(self%gwinfluence)) then
            do i = 1, size(self%gwinfluence)
                if (allocated(self%gwinfluence(i)%data)) then
                    if (size(self%gwinfluence(i)%data) == 0) then
                        deallocate(self%gwinfluence(i)%data)
                    else
                        call self%adjust_size(self%gwinfluence(i), field)
                        where(field%data == field%nodata) field%data = 0.0
                        self%gwinfluence(i) = field
                    endif
                endif
            enddo
        endif
    end subroutine

    subroutine read_observation_from_files(self, filenames, error)
        class(input_collection), intent(inout) :: self
        type(files), intent(in) :: filenames
        type(toml_error), allocatable, intent(out) :: error

        integer :: i

        if (trim(filenames%riverobs) /= "") then
            call self%read_input_from_file( &
                self%riverobs, filenames%riverobs, error &
            )
            if (allocated(error)) return
            self%riverobs%nodata = -2.
        endif

        if (trim(filenames%riverpumping) /= "") then
            call self%read_input_from_file( &
                self%riverpumping, filenames%riverpumping, error &
            )
            if (allocated(error)) return
        endif

        if (trim(filenames%groundwaterobs) /= "") then
            call self%read_input_from_file( &
                self%groundwaterobs, filenames%groundwaterobs, error &
            )
            if (allocated(error)) return
            self%groundwaterobs%nodata = 9999.
        endif

        if (trim(filenames%groundwaterpumping) /= "") then
            call self%read_input_from_file( &
                self%groundwaterpumping, filenames%groundwaterpumping, error &
            )
            if (allocated(error)) return
        endif

        if (allocated(filenames%groundwaterinfluence)) then
            if (allocated(self%gwinfluence)) deallocate(self%gwinfluence)
            associate(n => size(filenames%groundwaterinfluence))
                allocate(self%gwinfluence(n))
                do i = 1, n
                    if (trim(filenames%groundwaterinfluence(i)%txt) /= "") then
                        call self%read_input_from_file( &
                            self%gwinfluence(i), &
                            filenames%groundwaterinfluence(i)%txt, error &
                        )
                        if (allocated(error)) return
                    endif
                enddo
            end associate
        endif
    end subroutine read_observation_from_files

    subroutine read_input_from_file(self, myinput, file, error)
        class(input_collection), intent(inout) :: self
        class(input), intent(inout) :: myinput
        character(len=*), intent(in) :: file
        type(toml_error), allocatable, intent(out) :: error

        call myinput%init( &
            self%fmt%starting_date, &
            self%fmt%tstep%delta_sec &
        )
        call myinput%allocate_from_file(file, error)
        if (allocated(error)) return
        call myinput%read_data(file, error)
        if (allocated(error)) return
    end subroutine read_input_from_file

    subroutine set_deltat(self, error)
        class(input_collection), intent(inout) :: self
        type(toml_error), allocatable, intent(out) :: error

        integer :: ntimestep
        integer(kind=i8), allocatable :: d(:)

        ntimestep = self%rainfall%ntimestep

        if (ntimestep > 1) then
            allocate(d(ntimestep - 1))
            if (self%fmt%tstep%delta_sec == 0) then
                d = self%rainfall%dates(2:)%date_sec - self%rainfall%dates(:ntimestep-1)%date_sec
                self%deltat = int(d(ntimestep - 1), kind=i4)
            else
                ! Force reading time step in input format
                self%deltat = self%fmt%tstep%delta_sec
            endif
        else
            self%deltat = 86400
            allocate(d(1))
            d = 86400
            print '(a, a)', 'Warning: single date in the data, time step set', &
                ' to one day (default value). Be sure your data are in mm/day.'
        endif

        if ((.not. all(self%deltat == d)) .and. (self%fmt%tstep%delta_sec == 0)) then
            call make_error(error, ("Variable timesteps not allowed."))
            return
        endif
    end subroutine

    subroutine adjust_size(self, field, adjust_field)
        ! Adjust the size of field in order to take into
        ! account data that could extend beyond the
        ! rainfall date end.
        class(input_collection), intent(inout) :: self
        class(input), intent(in) :: field
        type(input), intent(out) :: adjust_field

        integer :: ntimestep
        integer :: i, j
        integer :: sfd
        integer(kind=i8) :: itmp

        associate( &
            rd => self%rainfall%dates%date_sec, &
            fd => field%dates%date_sec &
        )

        ntimestep = self%rainfall%ntimestep
        sfd = size(fd, dim=1)

        if (fd(sfd) > rd(self%rainfall%ntimestep)) then
            ntimestep = ntimestep + ceiling(real(fd(sfd) - rd(self%rainfall%ntimestep)) / self%deltat)
        endif

        call adjust_field%allocate_from_integer(ntimestep, field%nwatershed)
        adjust_field%nodata = field%nodata
        adjust_field%dates(1:self%rainfall%ntimestep) = self%rainfall%dates
        if (ntimestep > self%rainfall%ntimestep) then
            do i = self%rainfall%ntimestep + 1, ntimestep
                itmp = adjust_field%dates(i - 1)%date_sec + int(self%deltat, kind=i8)
                call adjust_field%dates(i)%init_from_sec(itmp)
            enddo
        endif
        adjust_field%ntimestep = ntimestep
        adjust_field%data = adjust_field%nodata

        do i = 1, adjust_field%ntimestep
            j = findloc(fd, adjust_field%dates(i)%date_sec, dim=1)
            if (j > 0) then
                adjust_field%data(i, :) = field%data(j, :)
            endif
        enddo
        end associate
    end subroutine

    subroutine check_size(self, field, error)
        class(input_collection), intent(inout) :: self
        class(input), intent(in) :: field
        type(toml_error), allocatable, intent(out) :: error

        logical, allocatable :: mask(:)
        character(len=256) :: label

        allocate(mask(self%rainfall%ntimestep))

        write(label, *) 'Inconsistent dates between meteorological inputs.'

        if (size(self%rainfall%dates) /= size(field%dates)) then
            call make_error(error, trim(label))
            return
        endif

        mask(:) = .false.
        where(self%rainfall%dates%date_sec /= field%dates%date_sec) mask = .true.
        if (any(mask)) then
            call make_error(error, trim(label))
            return
        endif
    end subroutine

    subroutine check_watershed_size(self, error)
        class(input_collection), intent(inout) :: self
        type(toml_error), allocatable, intent(out) :: error

        integer :: i
        character(len=256) :: label

        write(label, *) 'Columns number does not correspond to watersheds number in'

        if (allocated(self%riverobs%data)) then
            if (size(self%riverobs%data, 2) /= self%nwatershed) then
                call make_error(error, trim(label)//" riverobs file")
                return
            endif
        endif

        if (allocated(self%groundwaterobs%data)) then
            if (size(self%groundwaterobs%data, 2) /= self%nwatershed) then
                call make_error(error, trim(label)//" groundwaterobs file")
                return
            endif
        endif

        if (allocated(self%riverpumping%data)) then
            if (size(self%riverpumping%data, 2) /= self%nwatershed) then
                call make_error(error, trim(label)//" riverpumping file")
                return
            endif
        endif

        if (allocated(self%groundwaterpumping%data)) then
            if (size(self%groundwaterpumping%data, 2) /= self%nwatershed) then
                call make_error(error, trim(label)//" groundwaterpumping file")
                return
            endif
        endif

        if (allocated(self%gwinfluence)) then
            do i = 1, size(self%gwinfluence)
                if (allocated(self%gwinfluence(i)%data)) then
                    if (size(self%gwinfluence(i)%data, 2) /= self%nwatershed) then
                        call make_error(error, &
                            trim(label)//"groundwaterinfluence file")
                        return
                    endif
                endif
            enddo
        endif
    end subroutine

    subroutine apply_meteo_weights(self, watershed_tree, error)
        class(input_collection), intent(inout) :: self
        type(tree), intent(in) :: watershed_tree
        type(toml_error), allocatable, intent(out) :: error

        type(input) :: my_input
        
        call my_input%allocate_from_integer( &
            self%rainfall%ntimestep, watershed_tree%nwatershed &
        )
        my_input%dates = self%rainfall%dates
        my_input%ntimestep = self%rainfall%ntimestep
        my_input%nwatershed = watershed_tree%nwatershed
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
        type(toml_error), allocatable, intent(out) :: error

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
                        write(message, "(A, I0)") "Error in meteo.columns for watershed ", j
                        call make_error(error, trim(message))
                        return
                endif
                if (size(watershed_tree%watersheds(j)%meteo%weights) /= size(watershed_tree%watersheds(j)%meteo%zones)) then
                        write(message, "(A, I0)") "Error in meteo.weights for watershed ", j
                        call make_error(error, trim(message))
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