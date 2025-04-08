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
module mod_forecast_simulation
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_output_collection
    use mod_forecast_settings
    use mod_states
    use mod_ensemble_kalman_filter
    use mod_abstract_input_output
    use random
    use stdlib_kinds, only: i8 => int64
    use stdlib_sorting
    use stdlib_random, only: random_seed
    use stdlib_stats_distribution_normal, only: rvs_normal
    use stdlib_stats_distribution_uniform, only: rvs_uniform

    implicit none

    integer(kind=i8), private :: ii

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_collection) :: fcast_outputc
        type(forecast_settings) :: fcast
        integer, allocatable, private :: year_members(:)
    contains
        procedure :: init_forecast
        procedure, private :: set_norain
        procedure, private :: set_kalman_date
        procedure, private :: resize_input_collection
        procedure, private :: shift_pumping
        procedure :: get_emission_states
        procedure :: emit_ensemble_forecast
        procedure :: output_correction
        procedure, private :: output_correction_halflife
        procedure, private :: set_quantiles
        procedure, private :: process_quantiles
        procedure, private :: write_forecast_sim
        procedure, private :: set_header
        procedure, private :: process_obs
        procedure, private :: get_obs_dim
        procedure, private :: open_obs
        procedure, private :: open_obs_model
        procedure, private :: get_local_state_dim
        procedure, private :: open_local_state
        procedure, private :: check_limit_states
        procedure, private :: convert_to_model_obs2
        procedure, private :: foreward_model
        procedure, private :: perturb_meteo
        procedure, private :: apply_meteo
        procedure :: write_forecast_simulation_outputs
    end type

contains

    subroutine init_forecast( &
        self, &
        fcast, &
        sim_opts, &
        inputc_model, &
        init_states, &
        watershed_tree, &
        output_opts, &
        error &
    )
        class(forecast_simulation), intent(inout) :: self
        type(forecast_settings), intent(in) :: fcast
        type(input_collection), intent(in) :: inputc_model
        type(states_collection), intent(in) :: init_states
        type(simulation_settings), intent(in) :: sim_opts
        type(tree), intent(in) :: watershed_tree
        type(output_settings), intent(in) :: output_opts
        type(error_type), allocatable, intent(out) :: error

        type(input_collection) :: inputc
        type(simulation_settings) :: sim_opts2

        self%fcast = fcast
        sim_opts2 = sim_opts

        inputc = inputc_model

        ! Init forecast settings
        call inputc%set_deltat(error)

        if (allocated(error)) return
        call self%fcast%init(inputc%rainfall%dates, inputc%deltat, error)
        if (allocated(error)) return
    
        ! Init simulation settings
        call sim_opts2%config_simulation_settings( &
            inputc%rainfall%dates%date_sec, error &
        )
        if (allocated(error)) return

        ! Init emmission date
        if (self%fcast%emission_date%date_sec < &
            sim_opts2%starting_date%date_sec) then
            call fatal_error( &
                error, &
                "Emission date older than simulation starting date" &
            )
            return
        endif
        ! If necessary, add no rain
        if (allocated(self%year_members)) deallocate(self%year_members)
        allocate(self%year_members(size(self%fcast%year_members)))
        self%year_members = self%fcast%year_members

        call self%set_norain()

        ! If necessary, defined kalman starting date
        if (self%fcast%correction == 'enkf') then
            call self%set_kalman_date(error)
            if (allocated(error)) return
        endif

        ! Resize inputc
        call self%resize_input_collection(inputc)

        ! Init simulation
        call self%init_simulation( &
            sim_opts2, inputc, init_states, watershed_tree, output_opts, error &
        )

        ! Shift pumping if necessary
        call self%shift_pumping( &
            self%inputc%groundwaterpumping, error &
        )
        if (allocated(error)) return
        call self%shift_pumping( &
            self%inputc%riverpumping, error &
        )
        if (allocated(error)) return
    end subroutine

    subroutine set_norain(self)
        class(forecast_simulation), intent(inout) :: self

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

    subroutine set_kalman_date(self, error)
        class(forecast_simulation), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        integer(i8) :: iopti

        associate(w => self%watershed_tree%watersheds)
        
        do i = 1, self%watershed_tree%nwatershed
            if (w(i)%forecast%river%kalman_date%date_sec /= huge(ii)) then
                if (.not. allocated(self%inputc%riverobs%data))  then
                    call fatal_error(error, &
                        "No river observations for kalman filter")
                    return
                endif
                iopti = findloc( &
                    self%inputc%rainfall%dates%date_sec, &
                    w(i)%forecast%river%kalman_date%date_sec, dim=1 &
                )
                if (iopti /= 0) then
                    w(i)%forecast%river%ikalman_start = iopti
                else
                    call fatal_error(error, &
                        "River kalman date not found in simulation dates")
                    return
                endif
            endif
            if (w(i)%forecast%groundwater%kalman_date%date_sec /= huge(ii)) then
                if (.not. allocated(self%inputc%groundwaterobs%data))  then
                    call fatal_error(error, &
                        "No groundwater observations for kalman filter")
                    return
                endif
                iopti = findloc( &
                    self%inputc%rainfall%dates%date_sec, &
                    w(i)%forecast%groundwater%kalman_date%date_sec, dim=1 &
                )
                if (iopti /= 0) then
                    w(i)%forecast%groundwater%ikalman_start = iopti
                else
                    call fatal_error(error, &
                        "Groundwater kalman date not found in simulation dates")
                    return
                endif
            endif
            iopti = min( &
                w(i)%forecast%river%ikalman_start, &
                w(i)%forecast%groundwater%ikalman_start &
            )
            if (iopti == huge(ii)) then
                call fatal_error(error, &
                    "Kalman correction set but no kalman dates defined")
                return
            endif
        enddo

        end associate
    end subroutine

    subroutine resize_input_collection(self, inputc)
        class(forecast_simulation), intent(inout) :: self
        type(input_collection), intent(inout) :: inputc

        type(input_collection) :: inputc2
        type(my_date), allocatable :: dates(:)

        integer :: i

        associate( &
            nwat => inputc%rainfall%nwatershed, &
            rdates => inputc%rainfall%dates%date_sec, &
            rntimestep => inputc%rainfall%ntimestep &
        )


        ! Observations can extend beyond meteo ending date.
        call inputc%adjust_observation_size()

        ! Inputc2 : data and dates only for forecast scope.
        call inputc2%init(inputc%fmt)
        call inputc2%rainfall%allocate_from_integer( &
            self%fcast%ntimestep, nwat &
        )

        allocate(dates(self%fcast%ntimestep))
        call dates(1)%init_from_sec( &
            rdates(rntimestep) + int(inputc%deltat, i8) &
            )
        do i = 2, self%fcast%ntimestep
            call dates(i)%init_from_sec( &
                dates(i - 1)%date_sec + int(inputc%deltat, i8) &
            )
        end do

        inputc2%rainfall%dates = dates

        call inputc2%pet%allocate_from_integer( &
            self%fcast%ntimestep, nwat &
        )
        inputc2%pet%dates = dates

        if (allocated(inputc%snow%data)) then
            call inputc2%snow%allocate_from_integer( &
                self%fcast%ntimestep, nwat &
            )
            inputc2%snow%dates = dates
        endif

        if (allocated(inputc%temperature%data)) then
            call inputc2%temperature%allocate_from_integer( &
                self%fcast%ntimestep, nwat &
            )
            inputc2%temperature%dates = dates
        endif

        if (allocated(inputc%riverobs%data)) then
            call inputc2%riverobs%allocate_from_integer( &
                self%fcast%ntimestep, inputc%riverobs%nwatershed &
            )
            inputc2%riverobs%dates = dates
        endif

        if (allocated(inputc%groundwaterobs%data)) then
            call inputc2%groundwaterobs%allocate_from_integer( &
                self%fcast%ntimestep, inputc%groundwaterobs%nwatershed &
            )
            inputc2%groundwaterobs%dates = dates
        endif

        if (allocated(inputc%riverpumping%data)) then
            call inputc2%riverpumping%allocate_from_integer( &
                self%fcast%ntimestep, inputc%riverpumping%nwatershed &
            )
            inputc2%riverpumping%dates = dates
        endif

        if (allocated(inputc%groundwaterpumping%data)) then
            call inputc2%groundwaterpumping%allocate_from_integer( &
                self%fcast%ntimestep, inputc%groundwaterpumping%nwatershed &
            )
            inputc2%groundwaterpumping%dates = dates
        endif

        end associate
        ! When adding, adjust size of observations to be the same
        ! as rainfall.
        inputc = inputc + inputc2
    end subroutine

    subroutine shift_pumping(self, field, error)
        class(forecast_simulation), intent(inout) :: self
        type(input), intent(inout) :: field
        type(error_type), allocatable, intent(out) :: error

        integer :: istart
        integer :: iend
        integer(i8) :: end_sec

        if (allocated(field%data)) then
            if (self%fcast%pumping_date%date_sec /= huge(ii)) then
                istart = findloc(field%dates%date_sec, &
                    self%fcast%pumping_date%date_sec, dim=1)
                end_sec = self%fcast%pumping_date%date_sec + int(self%fcast%scope%delta_sec, i8)
                iend = findloc(field%dates%date_sec, end_sec, dim=1) - 1
                if ((istart == 0) .or. (iend == 0)) then
                    call fatal_error( &
                        error, "Pumping data not available for forecast." &
                    )
                    return
                endif
                call transfer_inputc_data( &
                    field, &
                    self%fcast%iemission + 1, self%fcast%iemission + self%fcast%ntimestep, & 
                    istart, iend &
                )
            endif
        endif
    end subroutine

    subroutine get_emission_states(self, final_states)
        !! Run the model in local and retrieve the model states at the forecast
        !! emission date
        class(forecast_simulation), intent(inout) :: self
        type(states_collection), intent(out) :: final_states

        ! Run until emission date
        !if (self%fcast%correction == 'enkf') then
        !    self%local_run => local_run_kalman
        !    call self%outputc%init_to_zeros()
        !    call self%set_states(self%init_states, self%sim_opts%istarting_date - 1)
        !    call self%run_strahler(self%sim_opts%istarting_date, self%fcast%iemission)
        !    self%local_run => local_run_standard
        !else
        self%local_run => local_run_standard
        call final_states%allocate_states( &
            self%watershed_tree%nwatershed, &
            self%watershed_tree%ngw_reservoir, &
            self%watershed_tree%nmax_conc, &
            self%watershed_tree%nmax_prop &
        )
        if (self%fcast%iemission > 1) then
            call self%super_run(iend=self%fcast%iemission - 1)
            call self%set_final_states()
            ! Get emission states
            call self%get_states(final_states, self%fcast%iemission - 1)
        endif

    end subroutine

    subroutine emit_ensemble_forecast(self, emit_states)
        !! Emit the ensemble forecast
        class(forecast_simulation), intent(inout) :: self
        type(states_collection), intent(in) :: emit_states

        type(input_collection) :: inputc_save
        type(my_date) :: start_date
        type(datetime) :: date
        integer(i8) :: end_sec
        integer :: i
        integer :: istart
        integer :: iend
        integer :: nmembers
        integer :: day
        type(forecast_output_collection) :: oc_local

        nmembers = size(self%year_members)

        call oc_local%init( &
            self%fcast%ntimestep + 1, &
            self%watershed_tree%nwatershed, &
            nmembers, &
            self%fcast%dates%date &
        )

        associate(oc => self%outputc)

        do i = 1, nmembers
            ! For each member, update of the scope while keeping the dates
            inputc_save = self%inputc
            day = self%fcast%day
            if (isLeapYear(self%fcast%emit_year) .and. (self%fcast%month == 2) .and. (self%fcast%day == 29)) then 
                if (.not. isLeapYear(self%year_members(i))) then
                    day = 28
                endif
            endif
            date = datetime( &
                year=self%year_members(i), &
                month=self%fcast%month, day=day, &
                hour=self%fcast%hour, minute=self%fcast%minute, &
                second=self%fcast%second, &
                millisecond=self%fcast%millisecond &
            )
            call start_date%init(date)

            istart = findloc(self%inputc%rainfall%dates%date_sec, &
                start_date%date_sec, dim=1) + 1
            end_sec = start_date%date_sec + int(self%fcast%scope%delta_sec, i8)
            iend = findloc(self%inputc%rainfall%dates%date_sec, &
                end_sec, dim=1)

            if (self%fcast%norain .and. (i == 1)) then
                self%inputc%rainfall%data(self%fcast%iemission + 1:, :) = 0.0
                if (allocated(self%inputc%snow%data)) deallocate(self%inputc%snow%data)
                if (allocated(self%inputc%temperature%data)) deallocate(self%inputc%temperature%data)
            else
                call transfer_inputc_data( &
                    self%inputc%rainfall, &
                    self%fcast%iemission + 1, self%fcast%iemission + self%fcast%ntimestep, & 
                    istart, iend &
                )
            endif

            call transfer_inputc_data( &
                self%inputc%pet,&
                self%fcast%iemission + 1, self%fcast%iemission  + self%fcast%ntimestep, & 
                istart, iend &
            )
            if (allocated(self%inputc%snow%data)) then
                call transfer_inputc_data( &
                    self%inputc%snow, &
                    self%fcast%iemission + 1, self%fcast%iemission + self%fcast%ntimestep, & 
                    istart, iend &
                )
            endif
            if (allocated(self%inputc%temperature%data)) then
                call transfer_inputc_data( &
                    self%inputc%temperature, &
                    self%fcast%iemission + 1, self%fcast%iemission + self%fcast%ntimestep, & 
                    istart, iend &
                )
            endif
            if (self%fcast%iemission > 1) then
                call self%set_states(emit_states, self%fcast%iemission - 1)
            endif
            call self%run_strahler( &
                self%fcast%iemission, &
                self%fcast%iemission + self%fcast%ntimestep &
            )

            oc_local%riverflow(i)%data = oc%riverflow%data( &
                self%fcast%iemission:self%fcast%iemission + self%fcast%ntimestep, : &
            )
            oc_local%watertable(i)%data = oc%watertable%data( &
                self%fcast%iemission:self%fcast%iemission + self%fcast%ntimestep, : &
            )
            self%inputc = inputc_save
        enddo

        if (self%fcast%quantiles_output) then
            call self%set_quantiles(oc_local, self%fcast_outputc)
        else
            self%fcast_outputc = oc_local
        endif

        end associate
    end subroutine

    subroutine set_quantiles(self, oc_local, oc_quantile)
        class(forecast_simulation), intent(inout) :: self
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
            self%fcast%ntimestep + 1, &
            self%watershed_tree%nwatershed, &
            nquantiles, &
            self%fcast%dates%date &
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
        class(forecast_simulation), intent(inout) :: self
        type(member), intent(in) :: inmembers(:)
        type(member), intent(inout) :: outmembers(:)

        real, allocatable :: values(:, :, :)
        integer :: i, j
        integer :: nquantiles
        integer :: nmembers

        nmembers = size(inmembers)
        nquantiles = size(outmembers)

        allocate( &
            values( &
                nmembers, self%fcast%ntimestep + 1, self%watershed_tree%nwatershed &
            ) &
        )

        do i = 1, nmembers
            values(i, :, :) = inmembers(i)%data
        enddo

        do j = 1, self%watershed_tree%nwatershed
            do i = 1, self%fcast%ntimestep + 1
                call ord_sort(values(:, i, j))
            enddo
        enddo

        associate (q => self%fcast%fcast_quantiles)
        do i = 1, nquantiles
            do j = 1, self%fcast%ntimestep + 1
                outmembers(i)%data(j, :) = &
                    (1 - q%remainder(i)) * values(q%num(i, 1), j, :) + &
                    q%remainder(i) * values(q%num(i, 2), j, :)
            enddo
        enddo
        end associate
    end subroutine

    subroutine transfer_inputc_data(iset, istart, iend, jstart, jend)
        type(input), intent(inout) :: iset
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: jstart
        integer, intent(in) :: jend

        iset%data(istart:iend, :) = iset%data(jstart:jend, :)
        iset%dates(istart:iend) = iset%dates(jstart:jend)
    end subroutine

    subroutine output_correction(self)
        class(forecast_simulation), intent(inout) :: self

        if (self%fcast%correction == 'halflife') then
            if (allocated(self%inputc%riverobs%data)) then
                call self%output_correction_halflife( &
                    self%fcast_outputc%riverflow, &
                    self%inputc%riverobs, &
                    self%watershed_tree%watersheds%forecast%river%halflife &
                )
            endif

            if (allocated(self%inputc%groundwaterobs%data)) then
                call self%output_correction_halflife( &
                    self%fcast_outputc%watertable, &
                    self%inputc%groundwaterobs, &
                    self%watershed_tree%watersheds%forecast%groundwater%halflife &
                )
            endif
        else if (self%fcast%correction == 'enkf') then
            self%watershed_tree%watersheds%forecast%river%ikalman_start = huge(ii)
            self%watershed_tree%watersheds%forecast%groundwater%ikalman_start = huge(ii)
        endif

    end subroutine

    subroutine output_correction_halflife(self, data_sim, data_obs, hl)
        class(forecast_simulation), intent(inout) :: self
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
        
        ! Loop over forecast members
        do i = 1, size(data_sim)
            error = 0.0
            coeff2 = coeff
            where(data_obs%data(self%fcast%iemission, :) /= data_obs%nodata) &
                error = data_sim(i)%data(1, :) - data_obs%data(self%fcast%iemission, :)
            where(hl /= 0.0) data_sim(i)%data(1, :) = data_sim(i)%data(1, :) - error 
            do j = 2, self%fcast%ntimestep
                data_sim(i)%data(j, :) = data_sim(i)%data(j, :) - error * coeff2
                coeff2 = coeff2 * coeff
                if (all(coeff2 == 0.0)) then
                    exit
                endif
            end do
            data_sim(i)%data = max(data_sim(i)%data, 0.)
        end do
    end subroutine

    subroutine write_forecast_sim(self, dir)
        class(forecast_simulation), intent(inout) :: self
        character(len=*), intent(in) :: dir

        character(len=:), allocatable :: name
        character(len=15), allocatable :: header(:)

        name = trim(dir)//'/riverflow.csv'
        call self%outputc%write_riverflow( &
            name, self%watershed_tree, 1, self%fcast%iemission &
        )
        name = trim(dir)//'/watertable.csv'
        call self%outputc%write_watertable( &
            name, self%watershed_tree, 1, self%fcast%iemission &
        )

        if (self%fcast%quantiles_output) then
            call self%set_header(self%fcast%quantiles, header)
        else
            call self%set_header(self%fcast%year_members, header)
        endif

        call self%fcast_outputc%write_riverflow_members( &
            dir, self%watershed_tree, header &
        )
        call self%fcast_outputc%write_watertable_members( &
            dir, self%watershed_tree, header &
        )
    end subroutine

    subroutine set_header(self, values, header)
        class(forecast_simulation), intent(inout) :: self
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

    subroutine process_obs(self, istep, ibas, obs, iekf_start, n, imode, o)
        class(forecast_simulation), intent(inout) :: self
        class(abstract_input_output), intent(inout) :: obs
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        integer(i8), intent(in) :: iekf_start
        integer, intent(inout) :: n
        integer, optional, intent(in) :: imode
        real, optional, intent(inout) :: o(:)

        integer :: mode

        if (present(imode)) then
            mode = imode
        else
            mode = 0
        endif

        if (istep <= self%iend) then
            if (allocated(obs%data) .and. (iekf_start /= huge(ii))) then
                if (obs%data(istep, ibas) /= obs%nodata) then
                    n = n + 1
                    if (mode == 0) then
                        return
                    else if (mode == 1) then
                        o(n) = obs%data(istep, ibas)
                    else 
                        obs%data(istep, ibas) = o(n)
                    endif
                endif
            endif
        endif
    end subroutine

    subroutine get_obs_dim(self, iq, ih, ibas, cond)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih
        integer, intent(in) :: ibas
        logical, intent(out) :: cond(:)

        integer :: ngw
        integer :: nriv

        nriv = 0
        ngw = 0
        cond = .false.

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)
        call self%process_obs( &
            iq, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, nriv &
        )
        if (nriv > 0) then
            cond(1) = .true.
        endif
        call self%process_obs( &
            ih, ibas, self%inputc%groundwaterobs, &
            ekf%groundwater%ikalman_start, ngw &
        )
        if (ngw > 0) then
            cond(2) = .true.
        endif
        end associate
    end subroutine

    subroutine open_obs(self, iq, ih, ibas, obs, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih, ibas
        real, intent(inout) :: obs(:)
        integer, intent(in) :: mode

        integer :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)
        call self%process_obs( &
            iq, ibas, self%inputc%riverobs, &
            ekf%river%ikalman_start, n, mode, &
            obs &
        )
        call self%process_obs( &
            ih, ibas, self%inputc%groundwaterobs, &
            ekf%groundwater%ikalman_start, n, mode, &
            obs &
        )
        end associate
    end subroutine

    subroutine open_obs_model(self, iq, ih, ibas, obs, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih, ibas
        real, intent(inout) :: obs(:)
        integer, intent(in) :: mode

        integer :: n

        n = 0

        associate(ekf => self%watershed_tree%watersheds(ibas)%forecast)


        if (allocated(self%inputc%riverobs%data)) then
            if (self%inputc%riverobs%data(iq, ibas) /= self%inputc%riverobs%nodata) then
                call self%process_obs( &
                    iq, ibas, self%outputc%riverflow, &
                    ekf%river%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        if (allocated(self%inputc%groundwaterobs%data)) then
            if (self%inputc%groundwaterobs%data(ih, ibas) /= self%inputc%groundwaterobs%nodata) then
                call self%process_obs( &
                    ih, ibas, self%outputc%watertable, &
                    ekf%groundwater%ikalman_start, n, mode, &
                    obs &
                )
            endif
        endif
        end associate
    end subroutine

    subroutine process_local_state(cond, n, imode, s, val)
        ! mode = 1 => get
        ! mode = 2 => set
        logical, intent(in) :: cond
        integer, intent(inout) :: n
        integer, optional, intent(in) :: imode
        real, optional, intent(inout) :: s(:)
        real, optional, intent(inout) :: val

        integer :: mode

        if (present(imode)) then
            mode = imode
        else
            mode = 0
        endif

        if (cond) then
            n = n + 1
            if (mode == 0) then
                return
            else if (mode == 1) then
                s(n) = val
            else
                val = s(n)
            endif
        endif
    end subroutine

    subroutine get_local_state_dim(self, ibas, n)
        ! Get dimension of observation vector
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        integer, intent(out) :: n

        integer :: i
        logical :: cond

        associate(watershed => self%watershed_tree%watersheds(ibas))

        n = 0

        cond = watershed%thornthwaite%capacity%value > 0
        call process_local_state(cond, n)

        cond = watershed%edijatno%capacity%value > 0
        call process_local_state(cond, n)

        cond = watershed%transfer%runoffseepage%value > 0
        call process_local_state(cond, n)

        cond = allocated(self%inputc%temperature%data)
        call process_local_state(cond, n)
        call process_local_state(cond, n)

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                cond = watershed%gw%res(i)%halflife%time%value > 0
                call process_local_state(cond, n)
            enddo
        endif
        end associate
    end subroutine

    subroutine open_local_state(self, ibas, s, mode)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(out) :: s(:)
        integer, intent(in) :: mode

        integer :: i
        integer :: n
        logical :: cond

        associate(watershed => self%watershed_tree%watersheds(ibas))

        n = 0

        cond = watershed%thornthwaite%capacity%value > 0
        call process_local_state(cond, n, mode, s, &
            watershed%thornthwaite%sw)

        cond = watershed%edijatno%capacity%value > 0
        call process_local_state(cond, n, mode, s, &
            watershed%edijatno%sw)

        cond = watershed%transfer%runoffseepage%value > 0
        call process_local_state(cond, n, mode, s, &
            watershed%transfer%h)

        cond = allocated(self%inputc%temperature%data)
        call process_local_state(cond, n, mode, s, &
            watershed%snow%h)
        call process_local_state(cond, n, mode, s, &
            watershed%snow%r)

        if (allocated(watershed%gw%res)) then
            do i = 1, size(watershed%gw%res)
                cond = watershed%gw%res(i)%halflife%time%value > 0
                call process_local_state(cond, n, mode, s, &
                    watershed%gw%res(i)%h)
            enddo
        endif

        end associate
    end subroutine

    subroutine check_limit_states(self, ibas, estates)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(inout) :: estates(:)

        integer :: n
        real :: p
        
        n = 0

        estates = max(estates, 1e-3)

        p = self%watershed_tree%watersheds(ibas)%thornthwaite%capacity%value
        if (p > 0) then
            n = n + 1
            estates(n) = min(estates(n), p)
        endif

        p = self%watershed_tree%watersheds(ibas)%edijatno%capacity%value
        if (p > 0) then
            n = n + 1
            estates(n) = min(estates(n), p)
        endif
    end subroutine

    subroutine convert_to_model_obs2(self, iq, ih, ibas)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: iq, ih
        integer, intent(in) :: ibas

        real :: flow_loc, flow_out

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc, &
            nconc => self%watershed_tree%nmax_conc &
        )

        if (iq <= self%iend) then
            flow_loc = watershed%river%concentration%delayed_flow( &
                    self%flow_local(:, ibas), iq, nconc)
            oc%riverflow_local%data(iq, ibas) = flow_loc
            ! Update outlet riverflow
            if (watershed%is_confluence) then
                ! No delay
                flow_out = sum( &
                    self%flow(iq, watershed%iupstream) &
                )
            else
                flow_loc = watershed%river%area_corr * 1e+3 * flow_loc / self%deltat! mm/dt => m3/s and km2 => m2
                flow_out = flow_loc + sum(self%delayed_upstream(iq, ibas))
            endif

            call self%riverflow_sum(iq, ibas, flow_out) ! Pumping + minimum riverflow
            self%flow(iq, ibas) = flow_out 
            oc%riverflow%data(iq, ibas) = flow_out
        endif

        call self%watertable_simulation(ih, ibas)

        end associate
    end subroutine

    subroutine perturb_meteo(self, ibas, nens, petp)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        integer, intent(in) :: nens
        real, allocatable, intent(out) :: petp(:, :, :)

        real :: w
        real :: epsilonp
        real :: tau(2)
        real :: rho(2)
        real, allocatable :: s(:, :)
        real, allocatable :: up(:, :)
        real, allocatable :: phip(:, :)

        integer :: i, j, k
        integer :: seed_put, seed_get

        allocate(s(2, nens))
        allocate(up(2, nens))
        allocate(phip(2, nens))
        allocate(petp(self%inputc%rainfall%ntimestep, 2, nens))

        w = 0.
        epsilonp = 0.65
        tau = (/86400., 2 * 86400./)
        rho(1) = 1 - self%deltat / tau(1)
        rho(2) = 1 - self%deltat / tau(2)
        s = 0.0
        up = 0.0
        phip = 0.0

        seed_put = 1
        call random_seed(seed_put, seed_get)

        ! Error initialization
        do i = 1, 2
            do j = 1, nens
                s(i, j) = rvs_uniform()
            enddo
        enddo

        do i = 1, self%inputc%rainfall%ntimestep
            seed_put = 1 + i
            call random_seed(seed_put, seed_get)

            do j = 1, 2
                do k = 1, nens
                    ! White noise
                    w = rvs_normal()
                    ! Error time evolution
                    s(j, k) = rho(j) * s(j, k) + sqrt(1 - rho(j)**2) * w
                enddo
            enddo

            ! Generation of uniform random numbers
            up = 0.5 * erfc(s / sqrt(2.0))

            ! Generation of the multiplicative perturbations of model inputs
            phip = (1 - epsilonp) + 2 * up * epsilonp

            petp(i, 1, :) = self%inputc%rainfall%data(i, ibas) * phip(1, :)
            petp(i, 2, :) = self%inputc%pet%data(i, ibas) * phip(2, :)
        enddo
        
        petp = max(petp, 0.0)
    end subroutine

    subroutine apply_meteo(self, ibas, petp)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: petp(:, :)

        self%inputc%rainfall%data(:, ibas) = petp(:, 1)
        self%inputc%pet%data(:, ibas) = petp(:, 2)
    end subroutine

    subroutine local_run_kalman(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas

        integer :: i, j, k, iq
        integer :: istep
        integer :: ndelay
        integer :: nobs_dim
        integer :: nens
        integer :: nobs_kalman
        type(ensemble_kalman_filter) :: ekf
        integer :: nstate, nstate2
        integer(kind=i8) :: istart_ekf
        logical, allocatable :: cond_ekf(:)
        logical :: cond

        real, allocatable :: estates(:, :)
        real, allocatable :: estates_var(:, :)
        real, allocatable :: eobs(:, :)
        real, allocatable :: dx(:)
        real, allocatable :: dpert(:, :)
        real, allocatable :: obs(:)
        real, allocatable :: obspert(:, :)
        real, allocatable :: estates_forward(:)

        real, allocatable :: petp_ens(:, :, :)
        real, allocatable :: petp_save(:, :)

        real :: mea
        integer :: n

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            conc => self%watershed_tree%watersheds(ibas)%river%concentration, &
            oc => self%outputc &
        )

        allocate(cond_ekf(2))

        ! Initialize variable
        mea = 0.0
        self%iend = iend
        cond = .false.
        ! Number of time step for smoother
        ndelay = conc%iceiling - conc%ifloor + 1
        ! Ensemble size
        nens = 100

        n = 0
        if (self%watershed_tree%watersheds(ibas)%thornthwaite%capacity%value /= 0.) then
            n = n + 1
        endif
        if (self%watershed_tree%watersheds(ibas)%edijatno%capacity%value /= 0.) then
            n = n + 1
        endif
        if (self%watershed_tree%watersheds(ibas)%transfer%runoffseepage%value > 0) then
            n = n + 1
        endif

        select type(self)
        class is (forecast_simulation)
            ! Model inputs perturbation
            allocate(petp_save(self%inputc%rainfall%ntimestep, 2))
            petp_save(:, 1) = self%inputc%rainfall%data(:, ibas)
            petp_save(:, 2) = self%inputc%pet%data(:, ibas)
            call self%perturb_meteo(ibas, nens, petp_ens)
            
            ! Get dimension of states vector
            call self%get_local_state_dim(ibas, nstate)

            ! Size of states to update
            nstate2 = nstate * ndelay

            ! Allocation
            allocate(estates(nstate2, nens))
            allocate(estates_forward(nstate2))
            allocate(estates_var(nstate, nstate))
            allocate(dx(nstate))
            estates = 0.0
            estates_var = 0.0
            estates_forward = 0.0
            dx = 0.0

            ! Maximum number of observations to take into account
            nobs_kalman = 0
            if (watershed%forecast%river%ikalman_start /= huge(ii)) then
                nobs_kalman = nobs_kalman + 1
            endif
            if (watershed%forecast%groundwater%ikalman_start /= huge(ii)) then
                nobs_kalman = nobs_kalman + 1
            endif

            ! Start of the enkf
            istart_ekf = min( &
                watershed%forecast%river%ikalman_start, &
                watershed%forecast%groundwater%ikalman_start &
            )

            ! Warm up for all ensemble members
            ! Initialize estates
            do i = 1, nens
                call self%open_local_state(ibas, estates(:nstate, i), 1)
                call self%apply_meteo(ibas, petp_ens(:, :, i))
                if (self%sim_opts%spinup_opts%cycles > 0) then
                    do j = 1, self%sim_opts%spinup_opts%cycles
                        do iq = self%sim_opts%spinup_opts%istarting_date + conc%iceiling, &
                            self%sim_opts%spinup_opts%iending_date + conc%iceiling
                            istep = iq - conc%iceiling
                            call self%foreward_model(ndelay, iq, istep, ibas, estates(:, i))
                        enddo
                    enddo
                endif
            enddo

            ! Loop over obs time step
            do i = istart + conc%iceiling, iend + conc%iceiling
                ! istep : loop mm reservoirs
                ! 1 <= istep <= iend = ntimestep
                istep = i - conc%iceiling

                cond = .false.
                ! If data assimilation initializing variable
                if (i >= max(istart_ekf, 1 + conc%iceiling)) then
                    ! Get observation dimension
                    call self%get_obs_dim(i, istep, ibas, cond_ekf)
                    nobs_dim = count(cond_ekf)

                    if (nobs_kalman > 1) then
                        if (watershed%forecast%variable == "watertable") then
                            cond = cond_ekf(2) ! priority to groundwater obs
                        else
                            cond = cond_ekf(1) ! priority to riverflow obs
                        endif
                    else
                        cond = nobs_dim == 1
                    endif

                    ! If observations available
                    if (cond) then
                        ! Allocations
                        if (allocated(obs)) deallocate(obs)
                        allocate(obs(nobs_dim))
                        obs = 0.0
                        if (allocated(obspert)) deallocate(obspert)
                        allocate(obspert(nobs_dim, nens))
                        obspert = 0.0
                        if (allocated(dpert)) deallocate(dpert)
                        allocate(dpert(nobs_dim, nens))
                        dpert = 0.0
                        call ekf%allocate_model(nstate2, nobs_dim)

                        if (allocated(eobs)) deallocate(eobs)
                        allocate(eobs(nobs_dim, nens))
                        eobs = 0.

                        ! Get observations
                        call self%open_obs(i, istep, ibas, obs, 1)

                        ! Error observations
                        if (nobs_dim == 1) then
                            if (cond_ekf(1)) then
                                ekf%e_observation = (0.1 * obs(1)) **2!max(q10**2, (0.1 * obs(1)) **2)
                            else
                                ekf%e_observation = 0.01
                            endif
                        else
                            ekf%e_observation(1, 1) = (0.1 * obs(1)) **2
                            ekf%e_observation(2, 2) = 0.01
                        endif
                    endif
                endif

                ! Loop over ensemble members
                do j = 1, nens
                    ! Perturbation of previous state
                    ! Perturb only if observation available
                    !if (cond) then
                    !    call perturb_states(nstate, estates_var(:, :, j), dx)
                    !    estates(:nstate, j) = estates(:nstate, j) + dx
                    !    ! Check limit states after perturbations
                    !    call self%check_limit_states(ibas, estates(:nstate, j))
                    !endif

                    call self%open_local_state(ibas, estates(:nstate, j), 2)
                    call self%apply_meteo(ibas, petp_ens(istep:istep + ndelay - 1, :, j))
                    call self%foreward_model(ndelay, i, istep, ibas, estates(:, j))
                    if (cond) then
                        ! Get observation model equivalent
                        call self%open_obs_model(i, istep, ibas, eobs(:, j), 1)
                    endif
                enddo

                ! Data Assimilation
                if (cond) then
                    ! Observation error covariance matrix
                    dpert = 0.0
                    do j = 1, nobs_dim
                        if (ekf%e_observation(j, j) /= 0.0) then
                            dpert(j, :) = rvs_normal(0.0, sqrt(ekf%e_observation(j, j)), nens) 
                        endif
                    enddo
                    do j = 1, nens
                        obspert(:, j) = obs + dpert(:, j)
                    enddo

                    ! Negative values not allowed
                    if (nobs_dim == 1) then
                        if (cond_ekf(1)) then
                            obspert = max(obspert, 0.0)
                        endif
                    else
                        obspert(1, :) = max(obspert(1, :), 0.0)
                    endif
                    ! Forecast error
                    call ekf%error_forecast(estates, eobs)

                    ! Compute K
                    call ekf%compute_k()

                    ! Analysis
                    do j = 1, nens
                        call ekf%analysis(obspert(:, j), eobs(:, j), estates(:, j))
                        ! Check limit states after analysis
                        call self%check_limit_states(ibas, estates(:, j))
                    enddo
                    
                    ! Variance of states
                    do j = 1, nstate
                        mea = sum(estates(j, :)) / nens
                        estates_var(j, j) = sum((estates(j, :) - mea)**2) / (nens - 1)
                    enddo
                    estates_var = sqrt(estates_var)
                    estates_var(1:n, 1:n) =  max(3., min(1.2, estates_var(1:n, 1:n)))

                    ! Perturb ensemble states
                    do j = 1, nens
                        do k = 1, nstate
                            dx(k) = rvs_normal(0.0, estates_var(k, k))
                        enddo
                        estates(:nstate, j) = estates(:nstate, j) + dx
                        call self%check_limit_states(ibas, estates(:nstate, j))
                    enddo
                endif

                ! Forward model converts states to model observations
                estates_forward(:nstate) = sum(estates(:nstate, :), dim=2) / nens
                call self%open_local_state(ibas, estates_forward(:nstate), 2) ! Set
                call self%apply_meteo(ibas, petp_save(istep:istep + ndelay - 1, :))
                call self%foreward_model(ndelay, i, istep, ibas, estates_forward)
            enddo
        
        end select

        end associate
    end subroutine

    subroutine foreward_model(self, ndelay, iq, istep, ibas, estates)
        class(forecast_simulation), intent(inout) :: self
        integer, intent(in) :: ndelay
        integer, intent(in) :: iq
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        real, intent(out) :: estates(:)

        integer :: k, k1, k2
        integer :: istep_k
        integer :: nstate

        nstate = size(estates) / ndelay

        do k = 1, ndelay
            istep_k = istep + (k-1)
            if (istep_k <= self%iend) then
                k1 = 1 + (k - 1) * nstate
                k2 = k * nstate
                if (.not. self%watershed_tree%watersheds(ibas)%is_confluence) then
                    call self%production_function(istep_k, ibas)
                    call self%transfer_function(istep_k, ibas)
                endif
                call self%local_riverflow_sum(istep_k, ibas, &
                    self%flow_local(istep_k, ibas)) ! mm
                call self%open_local_state(ibas, estates(k1:k2), 1)
            endif
        enddo
        call self%convert_to_model_obs2(iq, istep, ibas)
    end subroutine

    subroutine write_forecast_simulation_outputs(self, dir, error)
        class(forecast_simulation), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(error_type), allocatable, intent(out) :: error

        character(len=:), allocatable :: name
        character(len=:), allocatable :: dir2

        dir2 = trim(dir)//'/forecast'
        call create_directory(dir2, error)
        if (allocated(error)) return

        call self%write_forecast_sim(dir2)
    end subroutine
end module