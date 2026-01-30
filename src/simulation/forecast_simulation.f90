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
    use mod_abstract_input_output
    use mod_output
    use stdlib_kinds, only: i8 => int64
    use stdlib_sorting
    use tomlf_error, only : toml_error, make_error

    implicit none

    integer(kind=i8), private :: ii

    type, extends(opti_simulation) :: forecast_simulation
        type(forecast_output_collection) :: fcast_outputc
        type(forecast_settings) :: fcast
        integer, allocatable :: year_members(:)
    contains
        procedure :: init_forecast
        procedure, private :: set_norain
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
        procedure :: write_forecast_simulation_outputs
        procedure :: estimate_halflife_error
        procedure :: main_optim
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
        type(toml_error), allocatable, intent(out) :: error

        type(input_collection) :: inputc
        type(simulation_settings) :: sim_opts2

        self%fcast = fcast
        sim_opts2 = sim_opts

        inputc = inputc_model

        ! Init forecast settings
        call inputc%set_deltat(error)
        if (allocated(error)) return

        ! Init forecast correction value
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
            call make_error( &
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
        call inputc2%init(inputc%fmt, nwat)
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

        if (allocated(inputc%gwinfluence)) then
            allocate(inputc2%gwinfluence(size(inputc%gwinfluence)))
            do i = 1, size(inputc%gwinfluence)
                call inputc2%gwinfluence(i)%allocate_from_integer( &
                    self%fcast%ntimestep, inputc%gwinfluence(i)%nwatershed &
                )
                inputc2%gwinfluence(i)%dates = dates
            enddo
        endif

        end associate

        ! When adding, adjust observations size to be the same
        ! as rainfall. Adjust observed (pumping, river flow, gw levels) data to
        ! be consistent with the forecast lead time
        inputc = inputc + inputc2
    end subroutine

    subroutine shift_pumping(self, field, error)
        class(forecast_simulation), intent(inout) :: self
        type(input), intent(inout) :: field
        type(toml_error), allocatable, intent(out) :: error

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
                    call make_error( &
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
        call final_states%allocate_states( &
            self%watershed_tree%nwatershed, self%watershed_tree%tsizes &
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
            self%local_run => local_run_standard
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
        type(output), intent(in) :: inmembers(:)
        type(output), intent(inout) :: outmembers(:)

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
        endif

    end subroutine

    subroutine output_correction_halflife(self, data_sim, data_obs, hl)
        class(forecast_simulation), intent(inout) :: self
        type(output), intent(inout) :: data_sim(:)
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
            ! First record corresponds to the emission date
            where(hl /= 0.0) data_sim(i)%data(1, :) = data_sim(i)%data(1, :) - error 
            ! Then loop over all time steps until lead time.
            do j = 2, self%fcast%ntimestep + 1
                data_sim(i)%data(j, :) = data_sim(i)%data(j, :) - error * coeff2
                coeff2 = coeff2 * coeff
                if (all(coeff2 == 0.0)) then
                    exit
                endif
            end do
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

    subroutine write_forecast_simulation_outputs(self, dir, error)
        class(forecast_simulation), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(toml_error), allocatable, intent(out) :: error

        character(len=:), allocatable :: name
        character(len=:), allocatable :: dir2

        dir2 = trim(dir)//'/forecast'
        call create_directory(dir2, error)
        if (allocated(error)) return

        call self%write_forecast_sim(dir2)

        if (self%output_opts%toml) then
            name = trim(dir)//"/parameters.toml"
            call to_toml( &
                name, self%inputc%filenames, &
                self%inputc%fmt, self%output_opts, &
                self%sim_opts, self%opt, &
                self%fcast, self%watershed_tree, &
                error &
            )
            if (allocated(error)) return
        endif
    end subroutine

    subroutine main_optim(self, dur_opt, error)
        class(forecast_simulation), intent(inout) :: self
        real, intent(out) :: dur_opt(:, :)
        type(toml_error), allocatable, intent(out) :: error

        real, allocatable :: mean2(:, :) ! Watershed size

        real, allocatable :: pas(:, :)
        real, allocatable :: dur_min(:, :)
        real, allocatable :: dur_max(:, :)
        real, allocatable :: val(:, :)
        real, allocatable :: err_mini(:, :)
        integer, parameter :: nex_1 = 21, nex_2 = 15, nex_tot = nex_1 + nex_2
        integer :: iex, nex, ipass

        allocate(mean2, source=dur_opt)
        allocate(pas, source=dur_opt)
        allocate(dur_min, source=dur_opt)
        allocate(dur_max, source=dur_opt)
        allocate(val, source=dur_opt)
        allocate(err_mini, source=dur_opt)

        ! Estimation parameters
        dur_opt = 0.05
        dur_max = 4. * self%fcast%ntimestep
        dur_min = 0.25
        err_mini = 1.e10
        val = 1e-4

        ! calcul des paramètres de prèvision optimaux
        ! entre dur_min (= 0.25) et dur_max (= 4. * npas_previ)
        ! 2 passages de balayage
        do ipass = 1, 2
            select case (ipass)
            case (1)
                ! passage n 1
                ! 11 pas de variation de la 1/2 vie de la correction des écarts
                ! initiaux de simulation
                nex = nex_1
                pas = (dur_max - dur_min) / (nex + 1)
                dur_min = dur_min - pas
            case (2)
                ! passage n 2
                !  9 pas de variation de la 1/2 vie de la correction des écarts
                ! initiaux de simulation ou bien 19 pas si nécessaire
                dur_min = dur_opt - pas
                dur_max = dur_opt + pas
                where (dur_min < 0.05) dur_min = 0.05
                nex = nex_2
                pas = (dur_max - dur_min) / (nex + 1)
            end select

            do iex = 1, nex
                ! Tests different values
                val = dur_min + iex * pas
                call self%estimate_halflife_error(val, mean2, error)

                ! Keep the best values
                where(mean2 < err_mini)
                    err_mini = mean2
                    dur_opt = val
                end where
            enddo
        enddo
    end subroutine

    subroutine estimate_halflife_error(self, val, mean2, error)
        class(forecast_simulation), intent(inout) :: self
        real, intent(in) :: val(:, :)
        real, intent(out) :: mean2(:, :)
        type(toml_error), allocatable, intent(out) :: error

        type(states_collection) :: statesc
        type(forecast_settings) :: fcast_save
        logical, allocatable :: mask(:, :)
        integer, allocatable :: nval(:, :)
        integer, allocatable :: nmask(:)

        integer :: i, istart, iend

        fcast_save = self%fcast

        ! Initialization of mean2 to 0.
        mean2 = 0.

        ! Allocate for computing error criteria
        allocate(mask(self%fcast%ntimestep, self%watershed_tree%nwatershed))
        allocate(nval(self%watershed_tree%nwatershed, 2))
        allocate(nmask(self%watershed_tree%nwatershed))
        nmask = 0
        nval = 0

        ! Spinup and init to zero
        call self%outputc%init_to_zeros()
        self%local_run => local_run_standard
        call self%apply_spinup(self%init_states, statesc)
        call self%set_states(statesc, self%sim_opts%istarting_date - 1)

        call self%fcast_outputc%init( &
            self%fcast%ntimestep + 1, &
            self%watershed_tree%nwatershed, &
            1, self%fcast%dates%date &
        )

        self%local_run => local_run_standard
        ! For each time step, emit a forecast
        do i = self%sim_opts%istarting_date, fcast_save%iemission
            istart = i
            iend = i + self%fcast%ntimestep
            ! Set the current date as emission date
            self%fcast%emission_date = self%inputc%rainfall%dates(i)
            ! Reinit iemission with new emission date
            call self%fcast%set_iemission( &
                self%inputc%rainfall%dates%date_sec, error &
            )
            if (allocated(error)) return

            ! Save states
            call self%get_states(statesc, istart)
            call self%run_strahler(istart, iend)

            ! Update forecast outputs
            self%fcast_outputc%riverflow(1)%data = self%outputc%riverflow%data( &
                istart:iend, : &
            )
            self%fcast_outputc%watertable(1)%data = self%outputc%watertable%data( &
                istart:iend, : &
            )

            ! Update each watershed
            associate(w => self%watershed_tree%watersheds%forecast)
            where(w%river%halflife_estimation) &
                w%river%halflife = val(:, 1)
            where(w%groundwater%halflife_estimation) &
                w%groundwater%halflife = val(:, 2)
            end associate

            ! Correction with halflife paramter
            call self%output_correction()

            ! Compute the metric for river flow
            if (allocated(self%inputc%riverobs%data)) then
                associate( &
                    odata => self%inputc%riverobs%data(istart:iend, :), &
                    sdata => self%fcast_outputc%riverflow(1)%data &
                )

                mask = .true.
                where(odata == self%inputc%riverobs%nodata) mask = .false.

                ! Sum of mean error
                nmask = count(mask=mask, dim=1)
                where(nmask > 1)
                    mean2(:, 1) = mean2(:, 1) + sum((sdata - odata)**2, dim=1, mask=mask) / nmask
                    nval(:, 1) = nval(:, 1) + 1
                end where
                end associate
            end if

            if (allocated(self%inputc%groundwaterobs%data)) then
                ! Compute the metric for groundwater levels
                associate( &
                    odata => self%inputc%groundwaterobs%data(istart:iend, :), &
                    sdata => self%fcast_outputc%watertable(1)%data &
                )

                mask = .true.
                where(odata == self%inputc%groundwaterobs%nodata) mask = .false.

                ! Sum of mean error
                nmask = count(mask=mask, dim=1)
                where(nmask >= 1)
                    mean2(:, 2) = mean2(:, 2) + sum((sdata - odata)**2, dim=1, mask=mask) / nmask
                    nval(:, 2) = nval(:, 2) + 1
                end where
                end associate
            end if

            ! Set previous states for next time step
            call self%set_states(statesc, istart)
            call self%run_strahler(istart, istart)
        end do

        ! RMSE
        mean2 = sqrt(mean2 / nval)

        ! Save
        self%fcast = fcast_save
    end subroutine
end module