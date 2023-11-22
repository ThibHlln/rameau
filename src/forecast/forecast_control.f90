module mod_forecast_control
    use kind_parameter, only: i8
    use datetime_module
    use serde_error
    use stdlib_sorting
    
    use mod_input
    use mod_multiple_inputs
    use mod_forecast_options
    use mod_tree
    use mod_input_control
    use mod_output_control
    use mod_forecast_output_control
    use mod_forecast_simulation
    use mod_states_control
    use mod_forecast_quantiles
    use mod_my_date
    use mod_member

    implicit none

    integer(i8), private :: ii

    integer, private :: millisecond
    integer, private :: second
    integer, private :: minute
    integer, private :: hour
    integer, private :: day
    integer, private :: month
    integer, private :: emit_year

    type :: forecast_control
        type(forecast_options) :: fcast
        type(states_control) :: init_statesc
        integer :: iemission
        integer, private :: ntimestep
        integer, private :: nbasin
        integer, private :: deltat
        type(my_date), allocatable, private :: dates(:)
        integer, allocatable, private :: year_members(:)
        type(forecast_quantiles) :: fcast_quantiles
    contains
        procedure :: init => init_forecast_control
        procedure :: config_forecast
        procedure :: get_emission_states
        procedure :: emit_ensemble_forecast
        procedure :: output_correction_halflife
        procedure :: reallocate_output_control
        procedure :: set_default_inputc
        procedure, private :: set_default_year_members
        procedure, private :: set_norain
        procedure, private :: set_forecast_deltat
        procedure, private :: set_iemission
        procedure, private :: set_outputc
        procedure, private :: set_forecast_dates
        procedure, private :: set_quantiles
        procedure, private :: process_quantiles
        procedure, private :: check_scope
        procedure, private :: check_pumping_date
        procedure :: write_forecast
        procedure, private :: set_header
    end type

contains
    
    subroutine init_forecast_control(self, fcast)
        class(forecast_control), intent(inout) :: self
        type(forecast_options), intent(in) :: fcast

        self%fcast = fcast
    end subroutine

    subroutine set_default_inputc(self, inputc)
        class(forecast_control), intent(inout) :: self
        type(input_control), intent(inout) :: inputc

        call self%fcast%inputc%allocate_all_meteo_inputs()

        if (.not. allocated(self%fcast%inputc%rainfall%data)) then
            self%fcast%inputc%rainfall = inputc%rainfall
        endif

        if (.not. allocated(self%fcast%inputc%pet%data)) then
            self%fcast%inputc%pet = inputc%pet
        endif

        if (.not. allocated(self%fcast%inputc%temperature%data)) then
            self%fcast%inputc%temperature = inputc%temperature
        endif

        if (.not. allocated(self%fcast%inputc%snow%data)) then
            self%fcast%inputc%snow = inputc%snow
        endif

        if (.not. allocated(self%fcast%inputc%groundwaterpumping%data)) then
            self%fcast%inputc%groundwaterpumping = inputc%groundwaterpumping
        endif

        if (.not. allocated(self%fcast%inputc%riverpumping%data)) then
            self%fcast%inputc%riverpumping = inputc%riverpumping
        endif
    end subroutine

    subroutine set_default_year_members(self, dates)
        class(forecast_control), intent(inout) :: self
        type(my_date), intent(in) :: dates(:)

        type(my_date) :: start_date
        type(datetime) :: date
        integer :: year
        integer :: year_first
        integer :: year_last
        integer :: nyears
        integer :: i, j
        integer(i8) :: end_sec

        associate(years => dates%date%getYear())
        if (.not. allocated(self%fcast%year_members)) then
            year_first = minval(years)
            year_last = maxval(years)
            if (isLeapYear(emit_year) .and. (month == 2) .and. (day == 29)) then
                day = 28
            endif
            date = datetime(year=year_last, month=month, day=day,&
                hour=hour, minute=minute, second=second, &
                millisecond=millisecond)
            call start_date%init(date)
            end_sec = start_date%date_sec + int(self%fcast%scope%delta_sec, i8)
            if (.not. (any(dates%date_sec == start_date%date_sec) .and. &
                any(dates%date_sec == end_sec))) then
                nyears = year_last - year_first
            else
                nyears = year_last - year_first + 1
            endif
            j = 0
            do i = 1, nyears
                year = year_first + (i - 1)
                if (findloc(years, year, dim=1) /= 0) then
                    j = j + 1
                endif
            enddo
            allocate(self%fcast%year_members(j))
            j = 1
            do i = 1, nyears
                year = year_first + (i - 1)
                if (findloc(years, year, dim=1) /= 0) then
                    self%fcast%year_members(j) = year
                    j = j + 1
                endif
            enddo
        endif
        end associate
    end subroutine

    subroutine set_forecast_deltat(self, error)
        class(forecast_control), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer :: dt

        dt = self%fcast%inputc%deltat(1)
        if (.not. all(self%fcast%inputc%deltat == dt)) then
            call fatal_error(error, "Forecast not allowed with variable timesteps")
            return
        endif
        self%deltat = int(self%fcast%inputc%rainfall%dates(2)%date_sec - &
            self%fcast%inputc%rainfall%dates(1)%date_sec, i4)
    end subroutine

    subroutine set_iemission(self, dates, error)
        class(forecast_control), intent(inout) :: self
        integer(i8), intent(in) :: dates(:)
        type(error_type), allocatable, intent(inout) :: error

        if (self%fcast%emission_date%date_sec == huge(ii)) then
            call self%fcast%emission_date%init_from_sec(dates(size(dates)))
        endif

        millisecond = self%fcast%emission_date%date%getMillisecond()
        second = self%fcast%emission_date%date%getSecond()
        minute = self%fcast%emission_date%date%getMinute()
        hour = self%fcast%emission_date%date%getHour()
        day = self%fcast%emission_date%date%getDay()
        month = self%fcast%emission_date%date%getMonth()
        emit_year = self%fcast%emission_date%date%getYear()

        ! Find iemssion
        self%iemission = findloc(dates, self%fcast%emission_date%date_sec, dim=1)
        if (self%iemission == 0) then
            call fatal_error( &
                error, &
                "Emission date not available in meteorological dates" &
            )
            return
        endif
    end subroutine

    subroutine set_outputc(self, dates, basin_tree, outputc)
        class(forecast_control), intent(inout) :: self
        type(datetime), intent(in) :: dates(:)
        type(tree), intent(in) :: basin_tree
        type(output_control), intent(inout) :: outputc

        type(datetime), allocatable :: odates(:)
        integer :: i

        ! Define outputc - length until emission + scope
        allocate(odates(self%iemission + self%ntimestep))
        odates(1:self%iemission) = dates(1:self%iemission)
        do i = 1, self%ntimestep
            odates(self%iemission + i) = odates(self%iemission + i - 1) + &
                timedelta(seconds=self%deltat)
        enddo

        call outputc%init( &
            self%iemission + self%ntimestep, &
            odates, basin_tree &
        )
    end subroutine

    subroutine set_forecast_dates(self)
        class(forecast_control), intent(inout) :: self

        integer :: i

        ! Initialize forecast_output of simulation
        if (allocated(self%dates)) deallocate(self%dates)
        allocate(self%dates(self%ntimestep + 1))
        self%dates(1) = self%fcast%emission_date
        call self%dates(2)%init_from_sec(self%fcast%emission_date%date_sec + int(self%deltat, i8))
        do i = 3, self%ntimestep + 1
            call self%dates(i)%init_from_sec(self%dates(i-1)%date_sec + int(self%deltat, i8))
        end do
    end subroutine

    subroutine config_forecast( &
        self, init_statesc, inputc, outputc, basin_tree, error &
    )
        class(forecast_control), intent(inout) :: self
        type(states_control), intent(in) :: init_statesc
        type(input_control), intent(inout) :: inputc
        type(output_control), intent(inout) :: outputc
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error

        self%init_statesc = init_statesc

        ! Process forecast inputc
        call self%fcast%inputc%apply_meteo_weights(basin_tree, error)
        if (allocated(error)) return
        call self%set_default_inputc(inputc)
        call self%fcast%inputc%set_deltat()
        call self%fcast%inputc%check_meteo_size(error)
        if (allocated(error)) return

        ! Compute scope in terms of number of timesteps assuming a constant time
        ! step
        call self%set_forecast_deltat(error)
        if (allocated(error)) return
        self%ntimestep = floor(real(self%fcast%scope%delta_sec) / real(self%deltat))

        self%nbasin = basin_tree%nbasin

        ! If necessary, define the forecast emission date
        call self%set_iemission(inputc%rainfall%dates%date_sec, error)
        if (allocated(error)) return

        ! If necessary define the year_members
        call self%set_default_year_members(self%fcast%inputc%rainfall%dates)
        if (size(self%fcast%year_members) == 0) then
            call fatal_error( &
                error, "No year members defined." &
            )
            return
        endif

        ! Check if forecast rainfall has constant
        ! time step and if forecast scope is available
        call self%check_scope(self%fcast%inputc%rainfall%dates%date_sec, error)
        if (allocated(error)) return

        if (allocated(self%year_members)) deallocate(self%year_members)
        allocate(self%year_members(size(self%fcast%year_members)))
        self%year_members(:) = self%fcast%year_members(:)

        ! If necessary, add no rain
        call self%set_norain()

        ! Reajuste inputc until iemission
        call reallocate_meteo_input_control(inputc, 1, self%iemission)

        ! Define outputc for simulation
        call self%set_outputc(inputc%rainfall%dates(:)%date, basin_tree, outputc)
        call self%set_forecast_dates()

        if (self%fcast%quantiles_output) then
            call self%fcast_quantiles%init( &
                self%fcast%quantiles, size(self%fcast%year_members) &
            )
        endif

        ! Check pumping data
        call self%check_pumping_date( &
            self%fcast%inputc%riverpumping, &
            self%dates, error &
        )
        if (allocated(error)) return
        call self%check_pumping_date( &
            self%fcast%inputc%groundwaterpumping, &
            self%dates, error &
        )
        if (allocated(error)) return
    end subroutine 

    subroutine set_norain(self)
        class(forecast_control), intent(inout) :: self

        integer :: nmembers
        integer, allocatable :: tmp(:)

        ! Add no rain if necessary
        if (self%fcast%norain) then
            nmembers = size(self%year_members)
            allocate(tmp(nmembers))
            tmp(:) = self%year_members
            deallocate(self%year_members)
            allocate(self%year_members(nmembers + 1))
            self%year_members(1) = tmp(1)
            self%year_members(2:nmembers + 1) = tmp(:)
            deallocate(tmp)
        endif
    end subroutine

    subroutine check_scope(self, dates, error)
        ! Check if the forecast scope of the data field is part of the 
        ! forecast ensemble members.
        class(forecast_control), intent(inout) :: self
        integer(i8), intent(inout) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer :: year
        type(datetime) :: date
        type(my_date) :: start_date
        integer(i8) :: deltat(size(dates) - 1)
        integer(i8) :: end_sec

        ! Check the scope availability in data
        do i = 1, size(self%fcast%year_members)
            year = self%fcast%year_members(i)
            if (isLeapYear(emit_year) .and. (month == 2) .and. (day == 29)) then
                day = 28
            endif
            date = datetime(year=year, month=month, day=day,&
                hour=hour, minute=minute, second=second, &
                millisecond=millisecond)
            call start_date%init(date)
            end_sec = start_date%date_sec + int(self%fcast%scope%delta_sec, i8)
            if (.not. (any(dates(:) == start_date%date_sec) .and. &
                any(dates(:) == end_sec))) then
                call fatal_error(error, "Forecast scope outside of the&
                    & forecast ensemble members.")
                return
            endif
        enddo

        ! Check the input
        deltat = dates(2:) - dates(:size(dates) - 1)
        if (any(deltat /= deltat(1))) then
            call fatal_error(error, "Forecast only available with &
                & uniform timestep meteorological inputs.")
            return
        endif
    end subroutine 

    subroutine check_pumping_date(self, field, dates, error)
        class(forecast_control), intent(inout) :: self
        class(input), intent(inout) :: field
        type(my_date), intent(in) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

        integer :: ipumping_date

        if (allocated(field%data)) then
            if (self%fcast%pumping_date%date_sec == huge(ii)) then
                self%fcast%pumping_date%date_sec = field%dates(1)%date_sec
                ipumping_date = 1
            else
                ipumping_date = findloc( &
                    field%dates%date_sec, &
                    self%fcast%pumping_date%date_sec, dim=1 &
                )
                if (ipumping_date == 0) then
                    call fatal_error( &
                        error, "Pumping date not available in data" &
                    )
                    return
                endif
            endif
            if (size(field%data(ipumping_date:, :), dim=1) < self%ntimestep) then
                call fatal_error( &
                    error, &
                    "Not enough data for pumping forecast" &
                )
                return
            endif
            field%data(1:ipumping_date, :) = field%data(ipumping_date:, :)
            if (ipumping_date < self%ntimestep) then
                field%data(ipumping_date + 1:, :) = 0.0
            endif
            field%dates(:) = dates(:)
        endif
    end subroutine

    subroutine get_emission_states(self, sim, final_states)
        !! Run the model in local and retrieve the model states at the forecast
        !! emission date
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(inout) :: sim
        type(states_control), intent(inout) :: final_states

        ! Run until emission date
        call sim%run( &
            self%init_statesc, iend=self%iemission, spinup=.false. &
        )
        call sim%set_final_states()
        ! Get emission states
        call sim%basin_tree%get_states(final_states)
    end subroutine

    subroutine emit_ensemble_forecast(self, sim, emit_states)
        !! Emit the ensemble forecast
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(inout) :: sim
        type(states_control), intent(in) :: emit_states

        type(input_control) :: inputc_save
        type(input_control) :: inputc_local
        type(my_date) :: start_date
        type(datetime) :: date
        integer(i8) :: end_sec
        integer :: i
        integer :: istart
        integer :: iend
        integer :: nmembers
        type(forecast_output_control) :: oc_local

        nmembers = size(self%year_members)

        call oc_local%init( &
            self%ntimestep + 1, &
            self%nbasin, nmembers, self%dates%date &
        )

        associate(oc => sim%outputc)

        inputc_save = sim%inputc
        do i = 1, nmembers
            ! For each member, update of the scope while keeeping the dates
            inputc_local = self%fcast%inputc
            if (isLeapYear(emit_year) .and. (month == 2) .and. (day == 29)) then
                day = 28
            endif
            date = datetime( &
                year=self%year_members(i), &
                month=month, day=day,&
                hour=hour, minute=minute, second=second, &
                millisecond=millisecond &
            )
            call start_date%init(date)
            ! Find indice of first forecast time step
            istart = findloc(self%fcast%inputc%rainfall%dates%date_sec, &
                start_date%date_sec, dim=1)
            end_sec = start_date%date_sec + int(self%fcast%scope%delta_sec, i8)
            ! Find indice of last forecast time step
            iend = findloc(self%fcast%inputc%rainfall%dates%date_sec, &
                end_sec, dim=1)
            ! Adjust inputc_local
            call reallocate_meteo_input_control( &
                inputc_local, istart, iend, self%dates &
            )

            if (self%fcast%norain .and. i == 1) then
                inputc_local%rainfall%data(:, :) = 0.0
                inputc_local%pet%data(:, :) = 0.0
                if (allocated(inputc_local%snow%data)) deallocate(inputc_local%snow%data)
                if (allocated(inputc_local%temperature%data)) deallocate(inputc_local%temperature%data)
            endif

            if (allocated(inputc_local%riverpumping%data)) then
                inputc_local%riverpumping%dates(:) = inputc_local%rainfall%dates(:)
            endif
            if (allocated(inputc_local%groundwaterpumping%data)) then
                inputc_local%groundwaterpumping%dates(:) = inputc_local%rainfall%dates(:)
            endif

            inputc_local = inputc_save + inputc_local
            call sim%update_inputc(inputc_local)
            call sim%run( &
                emit_states, &
                self%iemission + 1, &
                self%iemission + self%ntimestep, &
                spinup=.false. &
            )
            oc_local%riverflow(i)%data(:, :) = oc%riverflow%data( &
                self%iemission:self%iemission + self%ntimestep, : &
            )
            oc_local%watertable(i)%data(:, :) = oc%watertable%data( &
                self%iemission:self%iemission + self%ntimestep, : &
            )
        enddo

        if (self%fcast%quantiles_output) then
            call self%set_quantiles(oc_local, sim%fcast_outputc)
        else
            sim%fcast_outputc = oc_local
        endif

        end associate
    end subroutine

    subroutine set_quantiles(self, oc_local, oc_quantile)
        class(forecast_control), intent(inout) :: self
        type(forecast_output_control), intent(in) :: oc_local
        type(forecast_output_control), intent(out) :: oc_quantile

        integer :: nquantiles
        integer :: istart
        integer :: iend

        nquantiles = size(self%fcast%quantiles)

        if (self%fcast%norain) then
            nquantiles = nquantiles + 1
        endif

        call oc_quantile%init( &
            self%ntimestep + 1, self%nbasin, nquantiles, self%dates%date &
        )

        if (self%fcast%norain) then
            oc_quantile%riverflow(1) = oc_local%riverflow(1)
            oc_quantile%watertable(1) = oc_local%watertable(1)
            istart = 2
        else
            istart = 1
        endif

        iend = nquantiles

        call self%process_quantiles( &
            oc_local%riverflow(istart:), &
            oc_quantile%riverflow(istart:iend) &
        )
        call self%process_quantiles( &
            oc_local%watertable(istart:), &
            oc_quantile%watertable(istart:iend) &
        )
    end subroutine

    subroutine process_quantiles(self, inmembers, outmembers)
        class(forecast_control), intent(inout) :: self
        type(member), intent(in) :: inmembers(:)
        type(member), intent(inout) :: outmembers(:)

        real, allocatable :: values(:, :, :)
        integer :: i, j
        integer :: nquantiles
        integer :: nmembers

        nmembers = size(inmembers)
        nquantiles = size(outmembers)

        allocate(values(nmembers, self%ntimestep + 1, self%nbasin))

        do i = 1, nmembers
            values(i, :, :) = inmembers(i)%data(:, :)
        enddo

        do j = 1, self%nbasin
            do i = 1, self%ntimestep + 1
                call ord_sort(values(:, i, j))
            enddo
        enddo

        associate (q => self%fcast_quantiles)
        do i = 1, nquantiles
            do j = 1, self%ntimestep + 1
                outmembers(i)%data(j, :) = &
                    (1 - q%remainder(i)) * values(q%num(i, 1), j, :) + &
                    q%remainder(i) * values(q%num(i, 2), j, :)
            enddo
        enddo
        end associate
    end subroutine

    subroutine output_correction_halflife(self, data_sim, data_obs, hl)
        class(forecast_control), intent(inout) :: self
        type(member), intent(inout) :: data_sim(:)
        type(input), intent(in) :: data_obs
        real, intent(in) :: hl(:)

        real, allocatable :: error(:), coeff(:), coeff2(:)
        integer :: i, j

        allocate(error(data_obs%nbasin))
        allocate(coeff(data_obs%nbasin))
        allocate(coeff2(data_obs%nbasin))

        error(:) = 0.0
        coeff(:) = 0.0
        where(hl(:) /= 0.0) coeff(:) = exp(-log(2.0) / hl(:))

        do i = 1, size(data_sim)
            coeff2(:) = coeff(:)
            where(data_obs%data(self%iemission, :) /= data_obs%nodata) &
                error = data_sim(i)%data(1, :) - data_obs%data(self%iemission, :)
            ! Forecast outputs includes emission date (time step 1) which is corrected.
            data_sim(i)%data(1, :) = data_sim(i)%data(1, :) - error(:)
            data_sim(i)%data(2, :) = data_sim(i)%data(2, :) - error(:)
            do j = 3, self%ntimestep + 1
                data_sim(i)%data(j, :) = data_sim(i)%data(j, :) - error(:) * coeff2(:)
                coeff2(:) = coeff2(:) * coeff2(:)
                if (all(coeff2(:) == 0.0)) then
                    exit
                endif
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
            sim%inputc%rainfall%dates(1:self%iemission)%date, &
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
        character(len=15), allocatable :: header(:)

        name = trim(dir)//'/riverflow.csv'
        call sim%outputc%write_riverflow( &
            name, sim%basin_tree, 1, self%iemission &
        )
        name = trim(dir)//'/watertable.csv'
        call sim%outputc%write_watertable( &
            name, sim%basin_tree, 1, self%iemission &
        )

        if (self%fcast%quantiles_output) then
            call self%set_header(self%fcast%quantiles, header)
        else
            call self%set_header(self%fcast%year_members, header)
        endif

        call sim%fcast_outputc%write_riverflow_members( &
            dir, sim%basin_tree, header &
        )
        call sim%fcast_outputc%write_watertable_members( &
            dir, sim%basin_tree, header &
        )
    end subroutine

    subroutine set_header(self, values, header)
        class(forecast_control), intent(inout) :: self
        integer, intent(in) :: values(:)
        character(len=15), allocatable, intent(out) :: header(:)

        integer :: i

        if (self%fcast%norain) then
            allocate(header(size(values) + 1))
            header(1) = "No_rain"
            do i = 1, size(values)
                write(header(i + 1), "(I15)") values(i)
            enddo
        else
            allocate(header(size(values)))
            do i = 1, size(values)
                write(header(i), "(I15)") values(i)
            enddo
        endif
    end subroutine

    subroutine reallocate_meteo_input_control(inputc, istart, iend, dates)
        type(input_control), intent(inout) :: inputc
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        type(my_date), optional, intent(in) :: dates(:)

        integer, allocatable :: tmp(:)

        call reallocate_input(inputc%rainfall, istart, iend)
        if (present(dates)) inputc%rainfall%dates(:) = dates(:)

        call reallocate_input(inputc%pet, istart, iend)
        if (present(dates)) inputc%pet%dates(:) = dates(:)

        if (allocated(inputc%snow%data)) then
            call reallocate_input(inputc%snow, istart, iend)
            if (present(dates)) inputc%snow%dates(:) = dates(:)
        endif

        if (allocated(inputc%temperature%data)) then
            call reallocate_input(inputc%temperature, istart, iend)
            if (present(dates)) inputc%temperature%dates(:) = dates(:)
        endif

        allocate(tmp(iend - istart + 1))
        tmp(:) = inputc%deltat(istart:iend)
        deallocate(inputc%deltat)
        allocate(inputc%deltat(size(tmp)))
        inputc%deltat(:) = tmp(:)
    end subroutine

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
    end subroutine
end module