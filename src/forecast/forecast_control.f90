module mod_forecast_control
    use serde_error
    
    use mod_input
    use mod_multiple_inputs
    use mod_forecast_options
    use mod_tree
    use mod_input_control
    use mod_output_control
    use mod_simulation
    use mod_forecast_output_control
    use mod_forecast_simulation
    use mod_states_control

    implicit none

    private

    integer :: millisecond
    integer :: second
    integer :: minute
    integer :: hour
    integer :: day
    integer :: month
    integer :: emit_year

    type, public :: forecast_control
        type(input_control) :: fcast_inputc
        type(forecast_options) :: fcast
        type(states_control) :: init_statesc
        integer :: iemission
        integer :: ntimestep
        type(timedelta) :: deltat
        type(datetime), allocatable, private :: dates(:)
    contains
        procedure :: init => init_forecast
        procedure :: init_inputc_from_files
        procedure :: config_forecast
        procedure :: get_emission_states
        procedure :: emit_ensemble_forecast
        procedure :: output_correction_halflife
        procedure :: reallocate_output_control
        procedure, private :: read_field
        procedure, private :: check_input_forecast
        procedure :: write_forecast
    end type

contains
    
    subroutine init_forecast(self, fcast)
        class(forecast_control), intent(inout) :: self
        type(forecast_options), intent(in) :: fcast
        self%fcast = fcast
    end subroutine

    subroutine init_inputc_from_files(self, inputc, basin_tree, error)
        class(forecast_control), intent(inout) :: self
        type(input_control), intent(inout) :: inputc
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error

        call self%fcast_inputc%init(self%fcast%input_fmt, basin_tree%nbasin)

        ! Define forecast rainfall
        call self%read_field( &
            self%fcast_inputc%rainfall, & ! Forecast field to defined
            self%fcast%files%rainfall, & ! Optional forecast filename
            inputc%rainfall, & ! Default forecast field
            basin_tree, &
            .false., error &
        )
        if (allocated(error)) return

        ! Define forecast pet - assume same size than rainfall
        call self%read_field( &
            self%fcast_inputc%pet, self%fcast%files%pet, &
            inputc%pet, basin_tree,  .true., error &
        )
        if (allocated(error)) return

        ! (optional) Snow
        call self%read_field( &
            self%fcast_inputc%snow, self%fcast%files%snow, &
            inputc%snow, basin_tree, .true., error &
        )
        if (allocated(error)) return

        ! (optional) Temperature
        call self%read_field( &
            self%fcast_inputc%temperature, self%fcast%files%temperature, &
            inputc%temperature, basin_tree,  .true., error &
        )
        if (allocated(error)) return
        call self%fcast_inputc%set_deltat()
    end subroutine

    subroutine config_forecast( &
        self, sim, init_statesc, inputc, outputc, basin_tree, error &
    )
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(inout) :: sim
        type(states_control), intent(in) :: init_statesc
        type(input_control), intent(inout) :: inputc
        type(output_control), intent(inout) :: outputc
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: j
        integer :: year_first
        integer :: year_last
        integer :: year
        type(datetime), allocatable :: dates(:)
        real :: dt

        self%init_statesc = init_statesc

        ! If necessary define the year_members
        associate(years => self%fcast_inputc%rainfall%dates%getYear())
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
        dt = real(self%fcast_inputc%deltat(1)%total_seconds())
        if (.not. all(self%fcast_inputc%deltat%total_seconds() == dt)) then
            call fatal_error(error, "Forecast not allowed with variable timesteps")
            return
        endif
        self%deltat = self%fcast_inputc%rainfall%dates(2) - &
            self%fcast_inputc%rainfall%dates(1)
        self%ntimestep = floor( &
            self%fcast%scope%total_seconds() / self%deltat%total_seconds() &
        )

        ! If necessary, define the forecast emission date
        if (self%fcast%emission_date%getYear() == 1900) then
            self%fcast%emission_date =  inputc%rainfall%dates( &
                size(inputc%rainfall%dates) &
            )
        endif
        millisecond = self%fcast%emission_date%getMillisecond()
        second = self%fcast%emission_date%getSecond()
        minute = self%fcast%emission_date%getMinute()
        hour = self%fcast%emission_date%getHour()
        day = self%fcast%emission_date%getDay()
        month = self%fcast%emission_date%getMonth()
        emit_year = self%fcast%emission_date%getYear()

        ! Check if forecast rainfall has constant
        ! time step and if forecast scope is available
        call self%check_input_forecast( &
            self%fcast_inputc%rainfall, error &
        )
        if (allocated(error)) return

        ! Find iemssion
        call find_date_pos( &
            self%fcast%emission_date, &
            inputc%rainfall%dates, &
            self%iemission &
        )
        ! Reajuste inputc until iemission
        call reallocate_input_control( & 
            inputc, 1, self%iemission, error &
        )
        if (allocated(error)) return

        ! Define outputc - length until emission + scope
        allocate(dates(self%iemission + self%ntimestep))
        dates(1: self%iemission) = inputc%rainfall%dates(:)
        do i = 1, self%ntimestep
            dates(self%iemission + i) = dates(self%iemission + i - 1) + &
                self%deltat
        enddo

        call outputc%init( &
            self%iemission + self%ntimestep, &
            dates, basin_tree &
        )

        ! Initialize forecast_output of simulation
        associate(fc => sim%fcast_outputc)

        if (allocated(fc%dates)) deallocate(fc%dates)
        allocate(fc%dates(self%ntimestep + 1))
        fc%dates(1) = self%fcast%emission_date
        fc%dates(2) = self%fcast%emission_date + self%deltat
        do j = 3, self%ntimestep
            fc%dates(j) = fc%dates(j-1) + self%deltat
        end do

        if (allocated(fc%riverflow)) deallocate(fc%riverflow)
        allocate(fc%riverflow(size(self%fcast%year_members)))
        if (allocated(fc%watertable)) deallocate(fc%watertable)
        allocate(fc%watertable(size(self%fcast%year_members)))

        do i = 1, size(self%fcast%year_members)
            call fc%riverflow(i)%init(self%ntimestep + 1, basin_tree%nbasin)
            call fc%watertable(i)%init(self%ntimestep + 1, basin_tree%nbasin)
        enddo

        end associate

    end subroutine 

    subroutine get_emission_states(self, sim, final_states)
        !! Run the model in local and retrieve the model states at the forecast
        !! emission date
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(inout) :: sim
        type(states_control), intent(inout) :: final_states

        ! Run until emission date
        call sim%run( &
            self%init_statesc, 1, self%iemission &
        )
        call sim%set_final_states()
        ! Get emission states
        call sim%basin_tree%get_states(final_states)
    end subroutine get_emission_states

    subroutine emit_ensemble_forecast(self, sim, emit_states, error)
        !! Emit the ensemble forecast
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(inout) :: sim
        type(states_control), intent(in) :: emit_states
        type(error_type), allocatable, intent(out) :: error

        type(input_control) :: inputc_save
        type(input_control) :: inputc_local
        type(datetime) :: start_date
        type(datetime) :: end_date
        integer :: i
        integer :: istart
        integer :: iend

        associate(oc => sim%outputc)

        inputc_save = sim%inputc
        do i = 1, size(self%fcast%year_members)
            ! For each member, update of the scope while keeeping the dates
            inputc_local = self%fcast_inputc
            if (isLeapYear(emit_year) .and. (month == 2) .and. (day == 29)) then
                day = 28
            endif
            start_date = datetime( &
                year=self%fcast%year_members(i), &
                month=month, day=day,&
                hour=hour, minute=minute, second=second, &
                millisecond=millisecond &
            )
            ! Find indice of first forecast time step
            call find_date_pos( &
                start_date, &
                self%fcast_inputc%rainfall%dates, istart &
            )
            end_date = start_date + self%fcast%scope
            ! Find indice of last forecast time step
            call find_date_pos( &
                end_date, self%fcast_inputc%rainfall%dates, iend &
            )
            ! Adjust inputc_local
            call reallocate_input_control( &
                inputc_local, &
                istart, iend, &
                error, &
                sim%fcast_outputc%dates &
            )
            if (allocated(error)) return
            inputc_local = inputc_save + inputc_local
            call sim%update_inputc(inputc_local)
            call sim%run( &
                emit_states, &
                self%iemission + 1, &
                self%iemission + self%ntimestep &
            )
            sim%fcast_outputc%riverflow(i)%data(:, :) = oc%riverflow%data( &
                self%iemission:self%iemission + self%ntimestep, : &
            )
            sim%fcast_outputc%watertable(i)%data(:, :) = oc%watertable%data( &
                self%iemission:self%iemission + self%ntimestep, : &
            )
        enddo

        end associate
    end subroutine emit_ensemble_forecast

    subroutine output_correction_halflife(self, data_sim, data_obs, hl)
        class(forecast_control), intent(inout) :: self
        type(member), intent(inout) :: data_sim(:)
        type(input), intent(in) :: data_obs
        real, intent(in) :: hl(:)

        real, allocatable :: error(:), coeff(:)
        integer :: i, j

        allocate(error(data_obs%nbasin))
        allocate(coeff(data_obs%nbasin))

        coeff(:) = 0.0
        where(hl(:) /= 0.0) coeff(:) = exp(-log(2.0) / hl(:))

        do i = 1, size(self%fcast%year_members)
            error(:) = 0.0
            where(data_obs%data(self%iemission, :) /= data_obs%nodata) &
                error = data_sim(i)%data(1, :) - data_obs%data(self%iemission, :)
            data_sim(i)%data(1, :) = data_sim(i)%data(1, :) - error(:)
            do j = 2, self%ntimestep + 1
                data_sim(i)%data(j, :) = data_sim(i)%data(j, :) - error(:) * coeff(:)
                coeff(:) = coeff(:) * coeff(:)
            end do
        end do
    end subroutine

    subroutine reallocate_output_control(self, sim, outputc)
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(in) :: sim
        type(output_control), intent(out) :: outputc

        integer :: i

        call outputc%init( &
            self%iemission, &
            sim%inputc%rainfall%dates(1:self%iemission), &
            sim%basin_tree &
        )
        associate(soc => sim%outputc, &
            oc => outputc)

        oc%total_runoff%data(:, :) = soc%total_runoff%data(1:self%iemission, :)
        oc%aet%data(:, :) = soc%aet%data(1:self%iemission, :)
        oc%upet%data(:, :) = soc%upet%data(1:self%iemission, :)

        oc%runoff%data(:, :) = soc%runoff%data(1:self%iemission, :)
        oc%seepage%data(:, :) = soc%seepage%data(1:self%iemission, :)
        oc%runoff_overflow%data(:, :) = soc%runoff_overflow%data(1:self%iemission, :)

        oc%riverflow%data(:, :) = soc%riverflow%data(1:self%iemission, :)
        oc%riverflow_local%data(:, :) = soc%riverflow_local%data(1:self%iemission, :)

        oc%watertable%data(:, :) = soc%watertable%data(1:self%iemission, :)
        do i = 1, sim%basin_tree%ngw_reservoir
            oc%gw_state(i)%data(:, :) = soc%gw_state(i)%data(1:self%iemission, :)
            oc%baseflow(i)%data(:, :) = soc%baseflow(i)%data(1:self%iemission, :)
            oc%exchanges_flow(i)%data(:, :) = soc%exchanges_flow(i)%data(1:self%iemission, :)
            oc%drainage(i)%data(:, :) = soc%drainage(i)%data(1:self%iemission, :)
            oc%gw_overflow(i)%data(:, :) = soc%gw_overflow(i)%data(1:self%iemission, :)
        enddo

        oc%crit_gw(:) = soc%crit_gw(:)
        oc%crit_river(:) = soc%crit_river(:)
        oc%crit_opti_gw(:) = soc%crit_opti_gw(:)
        oc%crit_opti_river(:) = soc%crit_opti_river(:)

        end associate
    end subroutine

    subroutine write_forecast(self, dir, sim)
        class(forecast_control), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(forecast_simulation), intent(inout) :: sim

        character(len=:), allocatable :: name

        name = trim(dir)//'/riverflow.csv'
        call sim%outputc%write_riverflow( &
            name, sim%basin_tree, 1, self%iemission &
        )
        name = trim(dir)//'/watertable.csv'
        call sim%outputc%write_watertable( &
            name, sim%basin_tree, 1, self%iemission &
        )

        call sim%fcast_outputc%write_riverflow_members( &
            dir, sim%basin_tree, self%fcast%year_members &
        )
        call sim%fcast_outputc%write_watertable_members( &
            dir, sim%basin_tree, self%fcast%year_members &
        )
    end subroutine

    subroutine read_field(self, field, filename, default_field, &
            basin_tree, check, error)
        class(forecast_control), intent(inout) :: self
        class(input), allocatable, intent(inout) :: field
        character(len=*), intent(in) :: filename
        class(input), intent(in) :: default_field
        type(tree), intent(in) :: basin_tree
        logical, intent(in) :: check
        type(error_type), allocatable, intent(out) :: error

        if (filename /= '') then
            call self%fcast_inputc%read_input_from_file( &
                field, filename, error, check &
            ) 
            if (allocated(error)) return
            call apply_weights(field%data, basin_tree, error)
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
            if (isLeapYear(emit_year) .and. (month == 2) .and. (day == 29)) then
                day = 28
            endif
            start_date = datetime(year=year, month=month, day=day,&
                hour=hour, minute=minute, second=second, &
                millisecond=millisecond)
            end_date = start_date + self%fcast%scope
            if (.not. (any(field%dates == start_date) .and. &
                any(field%dates == end_date))) then
                call fatal_error(error, "Forecast scope outside of the&
                    & forecast ensemble members.")
                return
            endif
        enddo

        ! Check the input
        deltat = field%dates(2:) - field%dates(:size(field%dates) - 1)
        if (any(deltat%total_seconds() /= deltat(1)%total_seconds())) then
            call fatal_error(error, "Forecast only available with &
                & uniform timestep meteorological inputs.")
            return
        endif
    end subroutine check_input_forecast

    subroutine reallocate_input_control(inputc, istart, iend, error, dates)
        type(input_control), intent(inout) :: inputc
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        type(error_type), allocatable, intent(out) :: error
        type(datetime), optional, intent(in) :: dates(:)

        type(timedelta), allocatable :: tmp(:)

        call reallocate_input(inputc%rainfall, istart, iend)
        if (present(dates)) inputc%rainfall%dates(:) = dates(:)
        call reallocate_input(inputc%pet, istart, iend)
        if (present(dates)) inputc%pet%dates(:) = dates(:)
        call inputc%check_size(inputc%pet, error)
        if (allocated(error)) return

        if (allocated(inputc%snow%data)) then
            call reallocate_input(inputc%snow, istart, iend)
            if (present(dates)) inputc%snow%dates(:) = dates(:)
            call inputc%check_size(inputc%snow, error)
            if (allocated(error)) return
        endif

        if (allocated(inputc%temperature%data)) then
            call reallocate_input(inputc%temperature, istart, iend)
            if (present(dates)) inputc%temperature%dates(:) = dates(:)
            call inputc%check_size(inputc%temperature, error)
            if (allocated(error)) return
        endif

        allocate(tmp(iend - istart + 1))
        tmp(:) = inputc%deltat(istart:iend)
        deallocate(inputc%deltat)
        allocate(inputc%deltat(size(tmp)))
        inputc%deltat(:) = tmp(:)
    end subroutine reallocate_input_control

    subroutine reallocate_input(field, istart, iend)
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

    subroutine find_date_pos(date, dates, ipos)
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