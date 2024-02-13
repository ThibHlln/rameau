module mod_forecast_control
    use kind_parameter, only: i8
    use datetime_module
    use serde_error
    use stdlib_sorting
    
    use mod_input
    use mod_multiple_inputs
    use mod_forecast_settings
    use mod_tree
    use mod_input_collection
    use mod_output_collection
    use mod_forecast_output_collection
    use mod_forecast_simulation
    use mod_states_collection
    use mod_forecast_quantiles
    use mod_forecast_correction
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
        type(forecast_settings) :: fcast
        !type(states_collection) :: init_statesc
        integer :: iemission
        integer :: ntimestep
        integer, private :: nwatershed
        integer :: deltat
        type(my_date), allocatable :: dates(:)
        integer, allocatable, private :: year_members(:)
        type(forecast_quantiles) :: fcast_quantiles
    contains
        procedure :: init => init_forecast_control
        procedure :: config_forecast
        procedure :: get_emission_states
        procedure :: emit_ensemble_forecast
        procedure :: output_correction_halflife
        procedure, private :: set_default_year_members
        procedure, private :: set_norain
        procedure, private :: set_iemission
        procedure, private :: set_forecast_dates
        procedure, private :: set_quantiles
        procedure, private :: process_quantiles
        procedure, private :: check_scope
        procedure :: write_forecast
        procedure, private :: set_header
    end type

contains
    
    subroutine init_forecast_control(self, fcast)
        class(forecast_control), intent(inout) :: self
        type(forecast_settings), intent(in) :: fcast

        self%fcast = fcast
    end subroutine

    subroutine set_default_year_members(self, dates, error)
        class(forecast_control), intent(inout) :: self
        type(my_date), intent(in) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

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

        if (size(self%fcast%year_members) == 0) then
            call fatal_error( &
                error, "No year members defined." &
            )
            return
        endif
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

    subroutine set_forecast_dates(self, deltat, error)
        class(forecast_control), intent(inout) :: self
        integer, intent(in) :: deltat(:)
        type(error_type), allocatable, intent(out) :: error

        integer :: i

        self%deltat = deltat(self%iemission)
        if (.not. all(deltat == self%deltat)) then
            call fatal_error(error, "Forecast not allowed with variable timesteps")
            return
        endif

        self%ntimestep = floor(real(self%fcast%scope%delta_sec) / real(self%deltat))

        if (allocated(self%dates)) deallocate(self%dates)
        allocate(self%dates(self%ntimestep))
        call self%dates(1)%init_from_sec(self%fcast%emission_date%date_sec + int(self%deltat, i8))
        do i = 2, self%ntimestep
            call self%dates(i)%init_from_sec(self%dates(i-1)%date_sec + int(self%deltat, i8))
        end do
    end subroutine

    subroutine set_kalman_date(cor, inputc, error)
        type(forecast_correction), intent(inout) :: cor(:)
        type(input_collection), intent(in) :: inputc
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer(i8) :: iopti

        do i = 1, size(cor)
            if (cor(i)%river%kalman_date%date_sec /= huge(ii)) then
                if (.not. allocated(inputc%riverobs%data))  then
                    call fatal_error(error, &
                        "No river observations for kalman filter")
                    return
                endif
                iopti = findloc( &
                    inputc%rainfall%dates%date_sec, &
                    cor(i)%river%kalman_date%date_sec, dim=1 &
                )
                if (iopti /= 0) then
                    cor(i)%river%ikalman_start = iopti
                else
                    call fatal_error(error, &
                        "River kalman date not found in simulation dates")
                    return
                endif
            endif
            if (cor(i)%groundwater%kalman_date%date_sec /= huge(ii)) then
                if (.not. allocated(inputc%groundwaterobs%data))  then
                    call fatal_error(error, &
                        "No groundwater observations for kalman filter")
                    return
                endif
                iopti = findloc( &
                    inputc%rainfall%dates%date_sec, &
                    cor(i)%groundwater%kalman_date%date_sec, dim=1 &
                )
                if (iopti /= 0) then
                    cor(i)%groundwater%ikalman_start = iopti
                else
                    call fatal_error(error, &
                        "Groundwater kalman date not found in simulation dates")
                    return
                endif
            endif
            iopti = min( &
                cor(i)%river%ikalman_start, &
                cor(i)%groundwater%ikalman_start &
            )
            if (iopti == huge(ii)) then
                call fatal_error(error, &
                    "Kalman correction set but no kalman dates defined")
                return
            endif
        enddo

    end subroutine

    subroutine config_forecast(self, inputc, watershed_tree, error)
        class(forecast_control), intent(inout) :: self
        type(input_collection), intent(inout) :: inputc
        type(tree), intent(in) :: watershed_tree
        type(error_type), allocatable, intent(out) :: error

        call self%set_iemission(inputc%rainfall%dates%date_sec, error)
        if (allocated(error)) return

        call self%set_forecast_dates(inputc%deltat, error)
        if (allocated(error)) return

        self%nwatershed = watershed_tree%nwatershed

        call self%set_default_year_members(inputc%rainfall%dates, error)
        if (allocated(error)) return

        call self%check_scope(inputc%rainfall%dates%date_sec, error)
        if (allocated(error)) return

        if (allocated(self%year_members)) deallocate(self%year_members)
        allocate(self%year_members(size(self%fcast%year_members)))
        self%year_members = self%fcast%year_members

        ! If necessary, add no rain
        call self%set_norain()

        if (self%fcast%quantiles_output) then
            call self%fcast_quantiles%init( &
                self%fcast%quantiles, size(self%fcast%year_members) &
            )
        endif
    end subroutine 

    subroutine set_norain(self)
        class(forecast_control), intent(inout) :: self

        integer :: nmembers
        integer, allocatable :: tmp(:)

        ! Add no rain if necessary
        if (self%fcast%norain) then
            nmembers = size(self%year_members)
            allocate(tmp(nmembers))
            tmp = self%year_members
            deallocate(self%year_members)
            allocate(self%year_members(nmembers + 1))
            self%year_members(1) = tmp(1)
            self%year_members(2:nmembers + 1) = tmp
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
            if ((start_date%date_sec < dates(1)) .and. (end_sec > dates(size(dates)))) then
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

    subroutine get_emission_states(self, sim, init_states, final_states)
        !! Run the model in local and retrieve the model states at the forecast
        !! emission date
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(inout) :: sim
        type(states_collection), intent(inout) :: init_states
        type(states_collection), intent(inout) :: final_states

        type(states_collection) :: init_spinup_states

        call sim%outputc%init_to_zeros()

        sim%local_run => local_run_standard
        call sim%apply_spinup(init_states, init_spinup_states)

        ! Run until emission date
        if (self%fcast%correction == 'ekf') then
            sim%local_run => local_run_kalman
        endif
        call sim%run(init_spinup_states, sim%sim_opts%istarting_date, self%iemission)
        sim%local_run => local_run_standard

        call sim%set_final_states()
        ! Get emission states
        call sim%watershed_tree%get_states(final_states)
    end subroutine

    subroutine emit_ensemble_forecast(self, sim, emit_states, error)
        !! Emit the ensemble forecast
        class(forecast_control), intent(inout) :: self
        type(forecast_simulation), intent(inout) :: sim
        type(states_collection), intent(in) :: emit_states
        type(error_type), allocatable, intent(out) :: error

        type(input_collection), target :: inputc_save
        type(my_date) :: start_date
        type(datetime) :: date
        integer(i8) :: end_sec
        integer :: i
        integer :: istart
        integer :: iend
        integer :: nmembers
        type(forecast_output_collection) :: oc_local

        nmembers = size(self%year_members)

        call oc_local%init( &
            self%ntimestep, &
            self%nwatershed, nmembers, self%dates%date &
        )

        associate(oc => sim%outputc)

        do i = 1, nmembers
            ! For each member, update of the scope while keeeping the dates
            inputc_save = sim%inputc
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

            istart = findloc(sim%inputc%rainfall%dates%date_sec, &
                start_date%date_sec, dim=1) + 1
            end_sec = start_date%date_sec + int(self%fcast%scope%delta_sec, i8)
            iend = findloc(sim%inputc%rainfall%dates%date_sec, &
                end_sec, dim=1)

            if (self%fcast%norain .and. (i == 1)) then
                sim%inputc%rainfall%data(:, :) = 0.0
                sim%inputc%pet%data(:, :) = 0.0
                if (allocated(sim%inputc%snow%data)) deallocate(sim%inputc%snow%data)
                if (allocated(sim%inputc%temperature%data)) deallocate(sim%inputc%temperature%data)
            endif

            call transfer_inputc_data( &
                sim%inputc%rainfall, &
                self%iemission + 1, self%iemission + self%ntimestep, & 
                istart, iend &
            )
            call transfer_inputc_data( &
                sim%inputc%pet,&
                self%iemission + 1, self%iemission  + self%ntimestep, & 
                istart, iend &
            )
            if (allocated(sim%inputc%snow%data)) then
                call transfer_inputc_data( &
                    sim%inputc%snow, &
                    self%iemission + 1, self%iemission + self%ntimestep, & 
                    istart, iend &
                )
            endif
            if (allocated(sim%inputc%temperature%data)) then
                call transfer_inputc_data( &
                    sim%inputc%temperature, &
                    self%iemission + 1, self%iemission + self%ntimestep, & 
                    istart, iend &
                )
            endif
            if (allocated(sim%inputc%groundwaterpumping%data)) then
                if (self%fcast%pumping_date%date_sec /= huge(ii)) then
                    istart = findloc(sim%inputc%rainfall%dates%date_sec, &
                        self%fcast%pumping_date%date_sec, dim=1)
                    end_sec = self%fcast%pumping_date%date_sec + int(self%fcast%scope%delta_sec, i8)
                    iend = findloc(sim%inputc%rainfall%dates%date_sec, end_sec, dim=1)
                    if (istart == 0) then
                        call fatal_error( &
                            error, "Pumping date not available in data" &
                        )
                        return
                    endif
                    call transfer_inputc_data( &
                        sim%inputc%groundwaterpumping, &
                        self%iemission + 1, self%iemission + self%ntimestep, & 
                        istart, iend &
                    )
                endif
            endif
            if (allocated(sim%inputc%riverpumping%data)) then
                if (self%fcast%pumping_date%date_sec /= huge(ii)) then
                    istart = findloc(sim%inputc%rainfall%dates%date_sec, &
                        self%fcast%pumping_date%date_sec, dim=1)
                    end_sec = self%fcast%pumping_date%date_sec + int(self%fcast%scope%delta_sec, i8)
                    iend = findloc(sim%inputc%rainfall%dates%date_sec, end_sec, dim=1)
                    if (istart == 0) then
                        call fatal_error( &
                            error, "Pumping date not available in data" &
                        )
                        return
                    endif
                    call transfer_inputc_data( &
                        sim%inputc%riverpumping, &
                        self%iemission + 1, self%iemission + self%ntimestep, & 
                        istart, iend &
                    )
                endif
            endif

            call sim%run( &
                emit_states, &
                self%iemission + 1, &
                self%iemission + self%ntimestep &
            )

            oc_local%riverflow(i)%data(:, :) = oc%riverflow%data( &
                self%iemission + 1:self%iemission + self%ntimestep, : &
            )
            oc_local%watertable(i)%data(:, :) = oc%watertable%data( &
                self%iemission + 1:self%iemission + self%ntimestep, : &
            )
            sim%inputc => inputc_save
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
        type(forecast_output_collection), intent(in) :: oc_local
        type(forecast_output_collection), intent(out) :: oc_quantile

        integer :: nquantiles
        integer :: istart
        integer :: iend

        nquantiles = size(self%fcast%quantiles)

        if (self%fcast%norain) then
            nquantiles = nquantiles + 1
        endif

        call oc_quantile%init( &
            self%ntimestep, self%nwatershed, nquantiles, self%dates%date &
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

        allocate(values(nmembers, self%ntimestep, self%nwatershed))

        do i = 1, nmembers
            values(i, :, :) = inmembers(i)%data(:, :)
        enddo

        do j = 1, self%nwatershed
            do i = 1, self%ntimestep 
                call ord_sort(values(:, i, j))
            enddo
        enddo

        associate (q => self%fcast_quantiles)
        do i = 1, nquantiles
            do j = 1, self%ntimestep
                outmembers(i)%data(j, :) = &
                    (1 - q%remainder(i)) * values(q%num(i, 1), j, :) + &
                    q%remainder(i) * values(q%num(i, 2), j, :)
            enddo
        enddo
        end associate
    end subroutine

    subroutine output_correction_halflife(self, data_emit, data_sim, data_obs, hl)
        class(forecast_control), intent(inout) :: self
        real, intent(in) :: data_emit(:)
        type(member), intent(inout) :: data_sim(:)
        type(input), intent(in) :: data_obs
        real, intent(in) :: hl(:)

        real, allocatable :: error(:), coeff(:), coeff2(:)
        integer :: i, j

        allocate(error(data_obs%nwatershed))
        allocate(coeff(data_obs%nwatershed))
        allocate(coeff2(data_obs%nwatershed))

        error = 0.0
        coeff = 0.0
        where(hl /= 0.0) coeff = exp(-log(2.0) / hl)
        
        do i = 1, size(data_sim)
            coeff2 = coeff
            where(data_obs%data(self%iemission, :) /= data_obs%nodata) &
                error = data_emit - data_obs%data(self%iemission, :)
            data_sim(i)%data(1, :) = data_sim(i)%data(1, :) - error
            do j = 2, self%ntimestep
                data_sim(i)%data(j, :) = data_sim(i)%data(j, :) - error * coeff2
                coeff2 = coeff2 * coeff
                if (all(coeff2 == 0.0)) then
                    exit
                endif
            end do
            data_sim(i)%data = max(data_sim(i)%data, 0.)
        end do
    end subroutine

    subroutine write_forecast(self, dir, sim)
        class(forecast_control), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(forecast_simulation), intent(inout) :: sim

        character(len=:), allocatable :: name
        character(len=15), allocatable :: header(:)

        name = trim(dir)//'/riverflow.csv'
        call sim%outputc%write_riverflow( &
            name, sim%watershed_tree, 1, self%iemission &
        )
        name = trim(dir)//'/watertable.csv'
        call sim%outputc%write_watertable( &
            name, sim%watershed_tree, 1, self%iemission &
        )

        if (self%fcast%quantiles_output) then
            call self%set_header(self%fcast%quantiles, header)
        else
            call self%set_header(self%fcast%year_members, header)
        endif

        call sim%fcast_outputc%write_riverflow_members( &
            dir, sim%watershed_tree, header &
        )
        call sim%fcast_outputc%write_watertable_members( &
            dir, sim%watershed_tree, header &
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

    !subroutine reallocate_meteo_input_collection(inputc, istart, iend, dates)
    !    type(input_collection), intent(inout) :: inputc
    !    integer, intent(in) :: istart
    !    integer, intent(in) :: iend
    !    type(my_date), optional, intent(in) :: dates(:)

    !    integer, allocatable :: tmp(:)

    !    call reallocate_input(inputc%rainfall, istart, iend)
    !    if (present(dates)) inputc%rainfall%dates(:) = dates(:)

    !    call reallocate_input(inputc%pet, istart, iend)
    !    if (present(dates)) inputc%pet%dates(:) = dates(:)

    !    if (allocated(inputc%snow%data)) then
    !        call reallocate_input(inputc%snow, istart, iend)
    !        if (present(dates)) inputc%snow%dates(:) = dates(:)
    !    endif

    !    if (allocated(inputc%temperature%data)) then
    !        call reallocate_input(inputc%temperature, istart, iend)
    !        if (present(dates)) inputc%temperature%dates(:) = dates(:)
    !    endif

    !    allocate(tmp(iend - istart + 1))
    !    tmp(:) = inputc%deltat(istart:iend)
    !    deallocate(inputc%deltat)
    !    allocate(inputc%deltat(size(tmp)))
    !    inputc%deltat(:) = tmp(:)
    !end subroutine

    !subroutine reallocate_input(field, istart, iend)
    !    class(input), allocatable, intent(inout) :: field
    !    integer, intent(in) :: istart
    !    integer, intent(in) :: iend
    !    
    !    type(input) :: tmp
    !    integer :: ntimestep

    !    ntimestep = iend - istart + 1

    !    if (allocated(field%data)) then
    !        tmp = field
    !        deallocate(field%data)
    !        deallocate(field%dates)
    !        field%ntimestep = ntimestep
    !        allocate(field%data( &
    !            field%ntimestep, &
    !            field%nwatershed &
    !        ))
    !        allocate(field%dates(field%ntimestep))
    !        field%data(:, :) = tmp%data(istart:iend, :)
    !        field%dates(:) = tmp%dates(istart:iend)
    !    endif
    !end subroutine

    subroutine transfer_inputc_data(iset, istart, iend, jstart, jend)
        type(input), intent(inout) :: iset
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: jstart
        integer, intent(in) :: jend

        iset%data(istart:iend, :) = iset%data(jstart:jend, :)
        iset%dates(istart:iend) = iset%dates(jstart:jend)
    end subroutine

end module