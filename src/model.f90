module mod_model
    use stdlib_kinds, only: i8 => int64
    use tomlf
    use iso_c_binding, only: c_int16_t, c_null_char
    use mod_keywords
    use mod_c_interface, only: c_setlocale

    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation

    use mod_tree

    use mod_input_collection
    use mod_output_collection
    use mod_opti_control
    use mod_forecast_control
    use mod_states_collection

    use mod_common_record
    use mod_watershed_record

    use mod_spinup_settings
    use mod_forecast_settings
    use mod_optimization_settings
    use mod_simulation_settings

    use mod_output_format

    use mod_my_date

    implicit none

    integer(i8), private :: ii

    interface
        function mkdir(path, mode) bind(c, name="mkdir")
            use iso_c_binding
            integer(c_int) :: mkdir
            character(kind=c_char, len=1) :: path(*)
            integer(c_int16_t), value :: mode
        end function mkdir
    end interface

    type :: model
        type(tree) :: watershed_tree
        type(input_collection) :: inputc
        type(states_collection) :: init_statesc
        type(simulation_settings) :: sim_opts

        type(output_format) :: output_fmt
        type(opti_control) :: optic
        type(forecast_control) :: forecastc
        type(error_type), allocatable :: error
    contains
        procedure :: check_size_states_collection
        procedure :: limit_observations
        procedure :: load_from_toml => model_load_from_toml
        procedure :: model_load_from_toml
        procedure :: dump_to_toml => model_dump_to_toml
        procedure :: model_dump_to_toml
        procedure :: write_simulation
        procedure :: write_outputs_from_toml
        procedure :: run_simulation
        procedure :: run_optimization
        procedure :: run_forecast
        procedure :: init_inputc_fcast
    end type

contains

    subroutine create_directory(name, error)
        character(len=*), intent(in) :: name
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        logical :: ex

        inquire(file=trim(name), exist=ex)

        if (.not. ex) then
            i = mkdir(trim(name)//c_null_char, int(o'770', c_int16_t))
            if (i /= 0) then
                call fatal_error(error, "Cannot create "//trim(name)//" directory")
                return
            endif
        endif
    end subroutine 

    subroutine load_bas_and_com(file_toml, com, bas, context, error)
        character(len=*), intent(in) :: file_toml
        type(toml_context), intent(inout) :: context
        type(common_record), intent(inout) :: com
        type(watershed_record), intent(inout) :: bas
        type(error_type), allocatable, intent(out) :: error

        call com%load(trim(file_toml), context, error)
        if (allocated(error)) return
        
        if (.not. allocated(com%forecast%quantiles)) then
            allocate(com%forecast%quantiles(5))
            com%forecast%quantiles = [10, 20, 50, 80, 90]
        endif

        if (trim(com%filenames%tree) /= "") then
            call bas%watershed_tree%config_tree_from_file(com%filenames%tree, error)
            if (allocated(error)) return
        else
            call bas%watershed_tree%config_default_tree()
        endif
        call bas%watershed_tree%set_nconfl()
        call bas%watershed_tree%set_strahler_order()

        call bas%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%watershed_tree%set_max_array_sizes()
        call bas%watershed_tree%set_meteo()
        call bas%watershed_tree%set_obslim()
    end subroutine

    subroutine dump_bas_and_com(file_toml, com, bas)
        character(len=*), intent(in) :: file_toml

        type(common_record), intent(inout) :: com
        type(watershed_record), intent(inout) :: bas

        integer :: iul

        call init_keywords()

        open(file=trim(file_toml), action='write', newunit=iul)
        call com%dump(iul)
        call bas%dump_watershed(iul)
        close(iul)
    end subroutine

    subroutine check_size_states_collection(self, error)
        class(model), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer :: i

        if (size(self%init_statesc%states) /= self%watershed_tree%nwatershed) then
            call fatal_error( &
                error, &
                "Inconsistent number of watersheds in states" &
            )
            return 
        endif

        do i = 1, self%watershed_tree%nwatershed
            if ( &
                size(self%init_statesc%states(i)%h_groundwater) /= &
                self%watershed_tree%ngw_reservoir &
            ) then
                call fatal_error( &
                    error, &
                    "Groundwater reservoirs number mismatch in the model states" &
                )
                return 
            endif
        enddo
    end subroutine

    subroutine limit_observations(self)
        class(model), intent(inout) :: self

        integer :: i 

        if (allocated(self%inputc%riverobs%data)) then
            associate(obs => self%inputc%riverobs%data)
            do i = 1, self%watershed_tree%nwatershed
                if (allocated(self%watershed_tree%watersheds(i)%river%obslim)) then
                    associate (ol => self%watershed_tree%watersheds(i)%river%obslim)
                    if (ol(2) - ol(1) >= 1e-6) then
                        where(obs(:, i) /= self%inputc%riverobs%nodata)
                            where(obs(:, i) < ol(1)) obs(:, i) = self%inputc%riverobs%nodata
                            where(obs(:, i) > ol(2)) obs(:, i) = self%inputc%riverobs%nodata
                        end where
                    endif
                    end associate
                endif
            enddo
            end associate
        endif

        if (allocated(self%inputc%groundwaterobs%data)) then
            associate(obs => self%inputc%groundwaterobs%data)
            do i = 1, self%watershed_tree%nwatershed
                if (allocated(self%watershed_tree%watersheds(i)%gw%obslim)) then
                    associate(ol => self%watershed_tree%watersheds(i)%gw%obslim)
                    if (ol(2) - ol(1) >= 1e-6) then
                        where(obs(:, i) /= self%inputc%groundwaterobs%nodata)
                            where(obs(:, i) < ol(1)) obs(:, i) = self%inputc%groundwaterobs%nodata
                            where(obs(:, i) > ol(2)) obs(:, i) = self%inputc%groundwaterobs%nodata
                        end where
                    endif
                    end associate
                endif
            enddo
            end associate
        endif
    end subroutine

    subroutine model_load_from_toml(self, file_toml, error)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: file_toml
        type(error_type), allocatable, intent(out) :: error

        type(common_record) :: com
        type(watershed_record) :: bas

        type(toml_context) :: context

        call c_setlocale()

        call init_keywords()
 
        call load_bas_and_com(file_toml, com, bas, context, error)
        if (allocated(error)) return

        self%output_fmt = com%output_fmt
        self%inputc%filenames = com%filenames
        self%watershed_tree = bas%watershed_tree

        ! Init inputc and load from files
        call self%inputc%init(com%input_fmt)
        call self%inputc%read_meteo_from_files(com%filenames, error)
        if (allocated(error)) return
        call self%inputc%read_observation_from_files(com%filenames, error)
        if (allocated(error)) return

        call self%inputc%check_required_field(error)
        if (allocated(error)) return

        call self%inputc%check_meteo_size(error)
        if (allocated(error)) return

        ! Init river time delay
        call self%watershed_tree%init_river_delay_time()

        ! Configure inital states
        if (trim(com%filenames%states) /= "") then
            call self%init_statesc%from_file( &
                com%filenames%states, error &
            )
            if (allocated(error)) return
        else
            call self%init_statesc%allocate_states( &
                self%watershed_tree%nwatershed, self%watershed_tree%ngw_reservoir, &
                self%watershed_tree%nmax_conc, self%watershed_tree%nmax_prop &
            )
            call self%init_statesc%set_default_states()
        endif

        ! If any, frame the observation values
        call self%limit_observations()

        ! Init optic
        call self%optic%init(com%opt)

        ! Init forecastc
        call self%forecastc%init(com%forecast)

        ! Init simulation options
        call self%sim_opts%init( &
            com%name, com%starting_date, com%spinup &
        )
        if (allocated(error)) return
    end subroutine

    subroutine model_dump_to_toml(self, file_toml, sim_opts, watershed_tree)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: file_toml
        type(simulation_settings), intent(in) :: sim_opts
        type(tree), intent(in) :: watershed_tree

        type(common_record) :: com
        type(watershed_record) :: bas

        call c_setlocale()

        com%name = sim_opts%name
        com%starting_date = sim_opts%starting_date
        com%spinup = sim_opts%spinup_opts
        com%input_fmt = self%inputc%fmt
        com%output_fmt = self%output_fmt
        com%filenames = self%inputc%filenames
        com%opt = self%optic%opt
        com%forecast = self%forecastc%fcast

        bas%watershed_tree = watershed_tree

        call dump_bas_and_com(file_toml, com, bas)
    end subroutine

    subroutine write_simulation(self, dir, sim, error)
        class(model), intent(inout) :: self
        character(len=1000), intent(in) :: dir
        class(simulation), intent(inout) :: sim
        type(error_type), allocatable, intent(out) :: error

        character(len=:), allocatable :: name
        character(len=1000) :: dir2

        name = trim(dir)//'/riverflow.csv'
        call sim%outputc%write_riverflow(name, sim%watershed_tree)
        name = trim(dir)//'/watertable.csv'
        call sim%outputc%write_watertable(name, sim%watershed_tree)

        if (self%output_fmt%states) then
            name = trim(dir)//'/final_states.csv'
            call sim%outputc%write_states(name, sim%watershed_tree)
        endif

        if (self%output_fmt%budget) then
            dir2 = trim(dir)//'/budget'
            call create_directory(dir2, error)
            if (allocated(error)) return

            call sim%outputc%write_budget(dir2, sim%watershed_tree)
        endif

        if (self%output_fmt%metrics) then
            name = trim(dir)//'/metrics_watertable.csv'
            call write_metrics_watertable( &
                name, sim%outputc%metrics_gw, self%watershed_tree &
            )
            name = trim(dir)//'/metrics_riverflow.csv'
            call write_metrics_riverflow( &
                name, sim%outputc%metrics_river, self%watershed_tree &
            )
        endif

        if (self%output_fmt%parameters) then
            name = trim(dir)//'/parameters.csv'
            call write_parameters(name, sim%watershed_tree)
        endif

        if (self%output_fmt%toml) then
            name = trim(dir)//"/parameters.toml"
            call self%dump_to_toml(name, sim%sim_opts, sim%watershed_tree)
        endif
    end subroutine

    subroutine write_outputs_from_toml(self, sim, error)
        class(model), intent(inout) :: self
        class(simulation), intent(inout) :: sim
        type(error_type), allocatable, intent(out) :: error

        character(len=:), allocatable :: name
        character(len=1000) :: dir
        character(len=1000) :: dir2

        call c_setlocale()

        write(dir, '("outputs-", A)') trim(sim%sim_opts%name)

        call create_directory(dir, error)
        if (allocated(error)) return

        ! Only simulation (no optimization nor forecast)
        select type(sim)
        type is (simulation)
            call self%write_simulation(dir, sim, error)
            if (allocated(error)) return
        end select

        ! Optimization or forecast. Optimization allows if forecast.
        select type(sim)
        class is (opti_simulation)
            if (self%optic%opt%maxit > 0) then
                call self%write_simulation(dir, sim, error)
                if (allocated(error)) return

                name = trim(dir)//'/metrics_optimization_watertable.csv'
                call write_metrics( &
                    name, sim%outputc%metrics_opti_gw, self%watershed_tree &
                )
                name = trim(dir)//'/metrics_optimization_riverflow.csv'
                call write_metrics( &
                    name, sim%outputc%metrics_opti_river, self%watershed_tree &
                )
            endif
        end select

        ! Only forecast (no optimizaion nor simulation)
        select type (sim)
        type is (forecast_simulation)
            dir2 = trim(dir)//'/forecast'
            call create_directory(dir2, error)
            if (allocated(error)) return

            call self%forecastc%write_forecast(dir2, sim)
        end select
    end subroutine

    subroutine run_simulation(self, sim, error)
        class(model), intent(inout) :: self
        class(simulation), intent(out) :: sim
        type(error_type), allocatable, intent(out) :: error

        type(output_collection) :: outputc
        type(input_collection) :: inputc
        type(states_collection) :: init_statesc

        ! Init inputc
        inputc = self%inputc
        call inputc%apply_meteo_weights(self%watershed_tree, error)
        if (allocated(error)) return
        call inputc%set_deltat(error)
        if (allocated(error)) return
        call inputc%adjust_observation_size()

        ! Init simulation settings
        call self%sim_opts%config_simulation_settings( &
            inputc%rainfall%dates%date_sec, error &
        )
        if (allocated(error)) return

        ! Init outputc 
        call outputc%init( &
            inputc%rainfall%ntimestep, &
            inputc%rainfall%dates%date, &
            self%watershed_tree &
        )

        ! Init init_statesc
        call init_statesc%allocate_states( &
            self%watershed_tree%nwatershed, self%watershed_tree%ngw_reservoir, &
            self%watershed_tree%nmax_conc, self%watershed_tree%nmax_prop &
        )
        call self%check_size_states_collection(error)
        if (allocated(error)) return
        call init_statesc%set_from_another_states(self%init_statesc)

        ! Init simulation
        call sim%init(self%sim_opts, inputc, outputc, self%watershed_tree)
        sim%local_run => local_run_standard

        ! Run simulation
        call sim%super_run(init_statesc)
        call sim%set_metrics()
        call sim%set_final_states()
    end subroutine

    subroutine run_optimization(self, sim, error, opt)
        !! Optimize the model parameters using the Rosenbrock algorithm
        !! (Rosenbrock, 1960)
        class(model), intent(inout) :: self
        class(simulation), intent(out) :: sim
        type(error_type), allocatable, intent(out) :: error
        type(optimization_settings), intent(in), optional :: opt

        type(output_collection) :: outputc
        type(input_collection) :: inputc
        type(states_collection) :: init_statesc
        type(optimization_settings) :: opt_save

        ! Init inputc
        inputc = self%inputc
        call inputc%apply_meteo_weights(self%watershed_tree, error)
        if (allocated(error)) return
        call inputc%set_deltat(error)
        if (allocated(error)) return
        call inputc%adjust_observation_size()

        ! Init simulation settings
        call self%sim_opts%config_simulation_settings( &
            inputc%rainfall%dates%date_sec, error &
        )
        if (allocated(error)) return

        ! Init outputc
        call outputc%init( &
            self%inputc%rainfall%ntimestep, &
            self%inputc%rainfall%dates%date, &
            self%watershed_tree &
        )

        ! Init init_statesc
        call init_statesc%allocate_states( &
            self%watershed_tree%nwatershed, self%watershed_tree%ngw_reservoir, &
            self%watershed_tree%nmax_conc, self%watershed_tree%nmax_prop &
        )
        call self%check_size_states_collection(error)
        if (allocated(error)) return
        call init_statesc%set_from_another_states(self%init_statesc)

        select type (sim)
        class is(opti_simulation)
            ! Init simulation
            call sim%init(self%sim_opts, inputc, outputc, self%watershed_tree)

            if (present(opt)) then
                opt_save = self%optic%opt
                call self%optic%init(opt)
            endif

            call self%optic%optimize(sim, init_statesc, error)

            sim%opt = self%optic%opt
            if (present(opt)) then
                call self%optic%init(opt_save)
            endif
            if (allocated(error)) return
        end select
    end subroutine 

    subroutine run_forecast(self, sim, error, fcast)
        class(model), intent(inout) :: self
        class(simulation), intent(out) :: sim
        type(error_type), allocatable, intent(out) :: error
        type(forecast_settings), intent(in), optional :: fcast

        type(input_collection) :: inputc
        type(output_collection) :: outputc
        type(states_collection) :: init_statesc
        type(forecast_settings) :: fcast_save
        type(states_collection) :: statesc

        if (present(fcast)) then
            fcast_save = self%forecastc%fcast
            call self%forecastc%init(fcast)
        endif

        ! Init inputc
        ! Mandatory since it builds the ntimestep x nwatershed data
        inputc = self%inputc
        call inputc%apply_meteo_weights(self%watershed_tree, error)
        if (allocated(error)) return
        call inputc%set_deltat(error)
        if (allocated(error)) return
        call inputc%adjust_observation_size()

        ! Init init_statesc
        call init_statesc%allocate_states( &
            self%watershed_tree%nwatershed, self%watershed_tree%ngw_reservoir, &
            self%watershed_tree%nmax_conc, self%watershed_tree%nmax_prop &
        )
        call self%check_size_states_collection(error)
        if (allocated(error)) return
        call init_statesc%set_from_another_states(self%init_statesc)

        ! Init simulation settings
        call self%sim_opts%config_simulation_settings( &
            inputc%rainfall%dates%date_sec, error &
        )
        if (allocated(error)) return

        select type(sim)
        class is (forecast_simulation)
            ! Config forecast
            call self%forecastc%config_forecast( &
                inputc, self%watershed_tree, error &
            )
            if (allocated(error)) return

            if (self%forecastc%fcast%emission_date%date_sec < &
                self%sim_opts%starting_date%date_sec) then
                call fatal_error( &
                    error, &
                    "Emission date older than simulation starting date" &
                )
                return
            endif

            ! Adapt inputc for forecast
            call self%init_inputc_fcast(inputc)

            call self%forecastc%shift_pumping(inputc%groundwaterpumping, error)
            if (allocated(error)) return
            call self%forecastc%shift_pumping(inputc%riverpumping, error)
            if (allocated(error)) return

            ! Build outputc from 1 to n + ntimestep
            call outputc%init(size(inputc%rainfall%dates), &
                inputc%rainfall%dates%date, self%watershed_tree)

            ! Init simulation
            call sim%init(self%sim_opts, inputc, outputc, self%watershed_tree)

            associate(t => sim%watershed_tree)

            if (self%forecastc%fcast%correction == 'enkf') then
                call set_kalman_date(t%watersheds%forecast, inputc, error)
                if (allocated(error)) return
            endif

            call statesc%allocate_states( &
                t%nwatershed, t%ngw_reservoir, t%nmax_conc, t%nmax_prop &
            )
            call self%forecastc%get_emission_states(sim, init_statesc, statesc)
            call self%forecastc%emit_ensemble_forecast(sim, statesc)

            if (self%forecastc%fcast%correction == 'halflife') then
                if (allocated(self%inputc%riverobs%data)) then
                    call self%forecastc%output_correction_halflife( &
                        sim%outputc%riverflow%data(self%forecastc%iemission, :), &
                        sim%fcast_outputc%riverflow, &
                        inputc%riverobs, &
                        t%watersheds%forecast%river%halflife &
                    )
                endif

                if (allocated(self%inputc%groundwaterobs%data)) then
                    call self%forecastc%output_correction_halflife( &
                        sim%outputc%watertable%data(self%forecastc%iemission, :), &
                        sim%fcast_outputc%watertable, &
                        inputc%groundwaterobs, &
                        t%watersheds%forecast%groundwater%halflife &
                    )
                endif
            else if (self%forecastc%fcast%correction == 'enkf') then
                t%watersheds%forecast%river%ikalman_start = huge(ii)
                t%watersheds%forecast%groundwater%ikalman_start = huge(ii)
            endif

            sim%fcast = self%forecastc%fcast
            if (present(fcast)) then
                call self%forecastc%init(fcast_save)
            endif
            end associate
        end select
    end subroutine

    subroutine init_inputc_fcast(self, in_inputc)
        class(model), intent(inout) :: self
        type(input_collection), intent(inout) :: in_inputc

        integer :: i
        integer(i8) :: deltat
        integer(i8) :: date_sec
        type(my_date), allocatable :: dates(:)
        type(input_collection) :: inputc

        associate( &
            n => in_inputc%rainfall%ntimestep, &
            ntimestep => self%forecastc%ntimestep &
        )
        deltat = int(in_inputc%deltat, kind=i8)

        allocate(dates(ntimestep))

        date_sec = in_inputc%rainfall%dates(n)%date_sec + deltat
        call dates(1)%init_from_sec(date_sec)
        do i = 2, ntimestep
            date_sec = dates(i - 1)%date_sec + deltat
            call dates(i)%init_from_sec(date_sec)
        enddo

        call inputc%init(self%inputc%fmt)
        call inputc%rainfall%allocate_from_integer( &
            ntimestep, self%watershed_tree%nwatershed &
        )
        inputc%rainfall%dates = dates

        call inputc%pet%allocate_from_integer( &
            ntimestep, self%watershed_tree%nwatershed &
        )
        inputc%pet%dates = dates

        if (allocated(self%inputc%snow%data)) then
            call inputc%snow%allocate_from_integer( &
                ntimestep, self%watershed_tree%nwatershed &
            )
            inputc%snow%dates = dates
        endif

        if (allocated(self%inputc%temperature%data)) then
            call inputc%temperature%allocate_from_integer( &
                ntimestep, self%watershed_tree%nwatershed &
            )
            inputc%temperature%dates = dates
        endif

        if (allocated(self%inputc%riverobs%data)) then
            call inputc%riverobs%allocate_from_integer( &
                ntimestep, self%watershed_tree%nwatershed &
            )
            inputc%riverobs%dates = dates
        endif

        if (allocated(self%inputc%groundwaterobs%data)) then
            call inputc%groundwaterobs%allocate_from_integer( &
                ntimestep, self%watershed_tree%nwatershed &
            )
            inputc%groundwaterobs%dates = dates
        endif

        if (allocated(self%inputc%riverpumping%data)) then
            call inputc%riverpumping%allocate_from_integer( &
                ntimestep, self%watershed_tree%nwatershed &
            )
            inputc%riverpumping%dates = dates
        endif

        if (allocated(self%inputc%groundwaterpumping%data)) then
            call inputc%groundwaterpumping%allocate_from_integer( &
                ntimestep, self%watershed_tree%nwatershed &
            )
            inputc%groundwaterpumping%dates = dates
        endif

        in_inputc = in_inputc + inputc
        end associate
    end subroutine
end module

