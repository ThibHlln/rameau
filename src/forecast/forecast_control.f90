module mod_forecast_control
    use serde_error
    
    use mod_input
    use mod_multiple_inputs
    use mod_forecast
    use mod_tree
    use mod_input_control
    use mod_outputs_control
    use mod_simulation

    implicit none

    private

    integer :: millisecond
    integer :: second
    integer :: minute
    integer :: hour
    integer :: day
    integer :: month

    type(output_control), target, public :: outputcf

    type, public :: forecast_control
        type(input_control) :: inputc
        type(input_control) :: inputcf
        type(output_control), pointer :: outputc => outputcf
        type(forecast) :: fcast
        type(simulation) :: sim
        integer :: iemission
        integer :: ntimestep
        type(timedelta) :: deltat
        type(datetime), allocatable, private :: dates(:)
    contains
        procedure :: init => init_forecast
        procedure :: get_emission_states
        procedure :: emit_ensemble_forecast
        procedure, private :: read_field
        procedure, private :: check_input_forecast
        procedure, private :: reallocate_input_control
        procedure, private :: reallocate_input
        procedure, private :: find_date_pos
        procedure :: write_forecast_outputs
    end type

contains

    subroutine init_forecast(self, fcast, inputc, basin_tree, name, error)
        class(forecast_control), intent(inout) :: self
        type(forecast), intent(in) :: fcast
        type(input_control), intent(in) :: inputc
        type(tree), intent(in) :: basin_tree
        character(len=*), intent(in) :: name
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: j
        integer :: year_first
        integer :: year_last
        integer :: year
        type(datetime), allocatable :: dates(:)
        
        self%fcast = fcast
        self%inputc = inputc
    
        call self%inputcf%init(self%fcast%input_fmt, basin_tree%nbasin)

        ! Define forecast rainfall
        call self%read_field( &
            self%inputcf%rainfall, & ! Forecast field to defined
            self%fcast%files%rainfall, & ! Optional forecast filename
            self%inputc%rainfall, & ! Default forecast field
            .false., error &
        )
        if (allocated(error)) return

        ! If necessary define the year_members
        associate(years => self%inputcf%rainfall%dates%getYear())
        if (.not. allocated(self%fcast%year_members)) then
            year_first = minval(years)
            year_last = maxval(years)
            j = 0
            do i = 1, year_last - year_first 
                year = year_first + (i - 1)
                if (findloc(years, year, dim=1) /= 0) then
                    j = j + 1
                endif
            enddo
            allocate(self%fcast%year_members(j))
            j = 1
            do i = 1, year_last - year_first
                year = year_first + (i - 1)
                if (findloc(years, year, dim=1) /= 0) then
                    self%fcast%year_members(j) = year
                    j = j + 1
                endif
            enddo
        endif
        end associate

        ! Compute scope in terms of number of timesteps assuming a constant time
        ! step
        self%deltat = self%inputcf%rainfall%dates(2) - &
            self%inputcf%rainfall%dates(1)
        self%ntimestep = floor( &
            self%fcast%scope%total_seconds() / self%deltat%total_seconds() &
        )

        ! If necessary, define the forecast emission date
        if (self%fcast%emission_date%getYear() == huge(i)) then
            self%fcast%emission_date =  self%inputc%rainfall%dates( &
                size(self%inputc%rainfall%dates) &
            )
        endif
        millisecond = self%fcast%emission_date%getMillisecond()
        second = self%fcast%emission_date%getSecond()
        minute = self%fcast%emission_date%getMinute()
        hour = self%fcast%emission_date%getHour()
        day = self%fcast%emission_date%getDay()
        month = self%fcast%emission_date%getMonth()

        ! Check if forecast rainfall has constant
        ! time step and if forecast scope is available
        call self%check_input_forecast( &
            self%inputcf%rainfall, error &
        )
        if (allocated(error)) return

        ! Define forecast pet - assume same size than rainfall
        call self%read_field( &
            self%inputcf%pet, self%fcast%files%pet, &
            self%inputc%pet, .true., error &
        )
        if (allocated(error)) return

        ! (optional) Snow
        call self%read_field( &
            self%inputcf%snow, self%fcast%files%snow, &
            self%inputc%snow, .true., error &
        )
        if (allocated(error)) return

        ! (optional) Temperature
        call self%read_field( &
            self%inputcf%temperature, self%fcast%files%temperature, &
            self%inputc%temperature, .true., error &
        )
        if (allocated(error)) return

        ! Find iemssion
        call self%find_date_pos( &
            self%fcast%emission_date, &
            self%inputc%rainfall%dates, &
            self%iemission &
        )
        ! Reajuste self%inputc until iemission
        call self%reallocate_input_control( & 
            self%inputc, 1, self%iemission, error &
        )
        if (allocated(error)) return

        ! Define outputc - length until emission + scope
        allocate(dates(self%iemission + self%ntimestep))
        dates(1: self%iemission) = self%inputc%rainfall%dates(:)
        do i = 1, self%ntimestep
            dates(self%iemission + i) = dates(self%iemission + i - 1) + &
                self%deltat
        enddo
        call self%outputc%init( &
            name, &
            self%iemission + self%ntimestep, &
            dates, basin_tree &
        )

        ! Allocate forecast dates
        if (allocated(self%dates)) deallocate(self%dates)
        allocate(self%dates(self%ntimestep))
        self%dates(1) = self%fcast%emission_date + self%deltat
        do j = 2, self%ntimestep
            self%dates(j) = self%dates(j-1) + self%deltat
        end do

        ! Initialisation de la simulation avec les inputc et outputc
        call self%sim%init(self%inputc, self%outputc, basin_tree, error)
        if (allocated(error)) return
        
    end subroutine init_forecast

    subroutine get_emission_states(self, states)
        !! Run the model in local and retrieve the model states at the forecast
        !! emission date
        class(forecast_control), intent(inout) :: self
        real, intent(out) :: states(:, :)
        !type(error_type), allocatable, intent(out) :: error

        ! Run jusqu'à la date d'émission et écriture
        call self%sim%run(1, self%iemission)
        ! Get emission states
        call self%sim%basin_tree%get_basin_states(states)
    end subroutine get_emission_states

    subroutine emit_ensemble_forecast(self, states, error)
        !! Emit the ensemble forecast
        class(forecast_control), intent(inout) :: self
        real, intent(in) :: states(:, :)
        type(error_type), allocatable, intent(out) :: error

        type(input_control) :: inputc_local
        type(datetime) :: start_date
        type(datetime) :: end_date
        integer :: i, j
        integer :: istart
        integer :: iend

        associate(sim => self%sim, &
            oc => self%sim%outputc)

        if (allocated(oc%forecast_results)) deallocate(oc%forecast_results)
        allocate( &
            oc%forecast_results( &
                self%ntimestep, &
                self%sim%basin_tree%nbasin, &
                size(self%fcast%year_members), &
                2 &
            ) &
        )

        do i = 1, size(self%fcast%year_members)
            ! For each member, update of the scope while keeeping the dates
            inputc_local = self%inputcf
            start_date = datetime( &
                year=self%fcast%year_members(i), &
                month=month, day=day,&
                hour=hour, minute=minute, second=second, &
                millisecond=millisecond &
            )
            call self%find_date_pos( &
                start_date + self%deltat, &
                self%inputcf%rainfall%dates, istart &
            )
            end_date = start_date + self%fcast%scope
            call self%find_date_pos( &
                end_date, self%inputcf%rainfall%dates, iend &
            )
            call self%reallocate_input_control( &
                inputc_local, &
                istart, iend, &
                error, self%dates &
            )
            if (allocated(error)) return
            inputc_local = self%inputc + inputc_local
            call sim%update_inputc(inputc_local)
            call sim%basin_tree%set_basin_states(states)
            call sim%run( &
                self%iemission + 1, self%iemission + self%ntimestep &
            )
            oc%forecast_results(:, :, i, 1) = oc%riverflow%data( &
                self%iemission + 1:self%iemission + self%ntimestep, : &
            )
            oc%forecast_results(:, :, i, 2) = oc%watertable%data( &
                self%iemission + 1:self%iemission + self%ntimestep, : &
            )
        enddo

        end associate
    end subroutine emit_ensemble_forecast

    subroutine write_forecast_outputs(self, error)
        class(forecast_control), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        type(datetime), allocatable :: dates(:)

        call self%outputc%write_outputs( &
            self%sim%basin_tree, error, 1, self%iemission &
        )
        if (allocated(error)) return
        call self%outputc%write_forecasts( &
            self%sim%basin_tree, &
            self%outputc%forecast_results(:, :, :, 1), &
            "riverflow", &
            self%fcast%year_members, &
            self%dates, &
            error &
        )
        if (allocated(error)) return
        call self%outputc%write_forecasts( &
            self%sim%basin_tree, &
            self%outputc%forecast_results(:, :, :, 2), &
            "watertable", &
            self%fcast%year_members, &
            self%dates, &
            error &
        )
        if (allocated(error)) return
    end subroutine write_forecast_outputs

    subroutine read_field(self, field, filename, default_field, check, error)
        class(forecast_control), intent(inout) :: self
        class(input), allocatable, intent(inout) :: field
        character(len=*), intent(in) :: filename
        class(input), intent(in) :: default_field
        logical, intent(in) :: check
        type(error_type), allocatable, intent(out) :: error

        integer :: i

        call self%inputcf%allocate_meteo_input(field)
        if (filename /= '') then
            call self%inputcf%read_input_from_file( &
                field, filename, error, check &
            ) 
            if (allocated(error)) return
            call apply_weights(field%data, self%sim%basin_tree, error)
            if (allocated(error)) return
        else
            field = default_field
        endif

    end subroutine read_field

    subroutine check_input_forecast(self, field, error)
        ! Check if the forecast scope of the data field is part of the 
        ! forecast ensemble members.
        class(forecast_control), intent(inout) :: self
        class(input), intent(inout) :: field
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: year
        type(datetime) :: start_date
        type(datetime) :: end_date
        type(timedelta) :: deltat(size(field%dates) - 1)

        ! Check the scope availability in data
        do i = 1, size(self%fcast%year_members)
            year = self%fcast%year_members(i)
            start_date = datetime(year=year, month=month, day=day,&
                hour=hour, minute=minute, second=second, &
                millisecond=millisecond)
            end_date = start_date + self%fcast%scope
            if (.not. (any(field%dates == start_date) .and. &
                any(field%dates == end_date))) then
                call fatal_error(error, "Error: forecast scope outside of the &
                    forecast ensemble members")
                return
            endif
        enddo

        ! Check the input
        deltat = field%dates(2:) - field%dates(:size(field%dates) - 1)
        if (any(deltat%total_seconds() /= deltat(1)%total_seconds())) then
            call fatal_error(error, "Error: forecast only available with &
                uniform timestep meteorological inputs")
            return
        endif
    end subroutine check_input_forecast

    subroutine reallocate_input_control(self, inputc, istart, iend, error, dates)
        class(forecast_control), intent(inout) :: self
        type(input_control), intent(inout) :: inputc
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        type(error_type), allocatable, intent(out) :: error
        type(datetime), optional, intent(in) :: dates(:)

        call self%reallocate_input(inputc%rainfall, istart, iend)
        if (present(dates)) inputc%rainfall%dates(:) = dates(:)
        call self%reallocate_input(inputc%pet, istart, iend)
        if (present(dates)) inputc%pet%dates(:) = dates(:)
        call inputc%check_timesteps(inputc%pet, error)
        if (allocated(error)) return

        if (allocated(inputc%snow%data)) then
            call self%reallocate_input(inputc%snow, istart, iend)
            if (present(dates)) inputc%snow%dates(:) = dates(:)
            call inputc%check_timesteps(inputc%snow, error)
            if (allocated(error)) return
        endif

        if (allocated(inputc%temperature%data)) then
            call self%reallocate_input(inputc%temperature, istart, iend)
            if (present(dates)) inputc%temperature%dates(:) = dates(:)
            call inputc%check_timesteps(inputc%temperature, error)
            if (allocated(error)) return
        endif
    end subroutine reallocate_input_control

    subroutine reallocate_input(self, field, istart, iend)
        class(forecast_control), intent(inout) :: self
        class(input), allocatable, intent(inout) :: field
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        
        type(input) :: tmp
        integer :: ntimestep

        ntimestep = iend - istart + 1

        if (allocated(field%data)) then
            tmp = field
            deallocate(field%data)
            deallocate(field%dates)
            field%ntimestep = ntimestep
            allocate(field%data( &
                field%ntimestep, &
                field%nbasin &
            ))
            allocate(field%dates(field%ntimestep))
            field%data(:, :) = tmp%data(istart:iend, :)
            field%dates(:) = tmp%dates(istart:iend)
        endif
    end subroutine reallocate_input

    subroutine find_date_pos(self, date, dates, ipos)
        class(forecast_control), intent(in) :: self
        type(datetime), intent(in) :: date
        type(datetime), intent(in) :: dates(:)
        integer, intent(out) :: ipos

        integer :: i

        do i = 1, size(dates)
            if (date == dates(i)) then
                ipos = i
                exit
            endif
        enddo
    end subroutine find_date_pos

end module mod_forecast_control