module mod_model
    use tomlf
    use iso_c_binding, only: c_int16_t, c_null_char

    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation

    use mod_tree

    use mod_input_control
    use mod_output_control
    use mod_opti_control
    use mod_forecast_control
    use mod_states_control

    use mod_common_record
    use mod_basin_record

    use mod_spinup_options
    use mod_forecast_options
    use mod_optimization
    use mod_simulation_options

    use mod_output_format

    use mod_my_date

    implicit none

    interface
        function mkdir(path, mode) bind(c, name="mkdir")
            use iso_c_binding
            integer(c_int) :: mkdir
            character(kind=c_char, len=1) :: path(*)
            integer(c_int16_t), value :: mode
        end function mkdir
    end interface

    type :: model
        type(tree) :: basin_tree
        type(input_control) :: inputc
        type(states_control) :: init_statesc
        type(simulation_options) :: sim_opts

        type(output_format) :: output_fmt
        type(opti_control) :: optic
        type(forecast_control) :: forecastc
    contains
        procedure :: check_inputc_nbasin
        procedure :: check_statesc_nbasin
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
        type(basin_record), intent(inout) :: bas
        type(error_type), allocatable, intent(out) :: error

        call com%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%basin_tree%config_tree_from_file(com%filenames%tree, error)
        if (allocated(error)) return

        call bas%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%basin_tree%set_ngw_reservoir()
        call bas%basin_tree%set_meteo()
    end subroutine

    subroutine dump_bas_and_com(file_toml, com, bas)
        character(len=*), intent(in) :: file_toml

        type(common_record), intent(inout) :: com
        type(basin_record), intent(inout) :: bas

        integer :: iul

        open(file=trim(file_toml), action='write', newunit=iul)
        call com%dump(iul)
        call bas%dump_basin(iul)
        close(iul)
    end subroutine

    subroutine check_statesc_nbasin(self, error)
        class(model), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer :: i

        if (size(self%init_statesc%states) /= self%basin_tree%nbasin) then
            call fatal_error( &
                error, &
                "Inconsistent number of basins in states" &
            )
            return 
        endif

        do i = 1, self%basin_tree%nbasin
            if ( &
                size(self%init_statesc%states(i)%h_groundwater) /= &
                self%basin_tree%ngw_reservoir &
            ) then
                call fatal_error( &
                    error, &
                    "Inconsistent number of groundwater reservoirs in states" &
                )
                return 
            endif
        enddo
    end subroutine

    subroutine check_inputc_nbasin(self, error)
        class(model), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        if (size(self%inputc%rainfall%data, dim=2) /= self%basin_tree%nbasin) then
            call fatal_error( &
                error, &
                "Inconsistent number of basins in observation/meteo inputs" &
            )
            return 
        endif
    end subroutine

    subroutine limit_observations(self)
        class(model), intent(inout) :: self

        integer :: i 

        if (allocated(self%inputc%riverobs%data)) then
            associate(obs => self%inputc%riverobs%data)
            do i = 1, self%basin_tree%nbasin
                if (allocated(self%basin_tree%basins(i)%river%obslim)) then
                    associate (ol => self%basin_tree%basins(i)%river%obslim)
                    if (ol(1) - ol(2) >= 1e-6) then
                        where(obs(:, i) /= self%inputc%riverobs%nodata)
                            where(obs(:, i) < ol(1)) obs(:, i) = ol(1)
                            where(obs(:, i) > ol(2)) obs(:, i) = ol(2)
                        end where
                    endif
                    end associate
                endif
            enddo
            end associate
        endif

        if (allocated(self%inputc%groundwaterobs%data)) then
            associate(obs => self%inputc%groundwaterobs%data)
            do i = 1, self%basin_tree%nbasin
                if (allocated(self%basin_tree%basins(i)%gw%obslim)) then
                    associate(ol => self%basin_tree%basins(i)%gw%obslim)
                    if (ol(1) - ol(2) >= 1e-6) then
                        where(obs(:, i) /= self%inputc%groundwaterobs%nodata)
                            where(obs(:, i) < ol(1)) obs(:, i) = ol(1)
                            where(obs(:, i) > ol(2)) obs(:, i) = ol(2)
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
        type(basin_record) :: bas

        type(toml_context) :: context
 
        call load_bas_and_com(file_toml, com, bas, context, error)
        if (allocated(error)) return

        self%output_fmt = com%output_fmt
        self%inputc%filenames = com%filenames
        self%basin_tree = bas%basin_tree

        ! Init inputc and load from files
        call self%inputc%init(com%input_fmt, self%basin_tree%nbasin)
        call self%inputc%read_meteo_from_files(com%filenames, error)
        if (allocated(error)) return
        call self%inputc%read_observation_from_files(com%filenames, error)
        if (allocated(error)) return

        call self%inputc%check_required_field(error)
        if (allocated(error)) return

        call self%inputc%check_meteo_size(error)
        if (allocated(error)) return
        call self%inputc%check_observation_size(error)
        if (allocated(error)) return

        call self%check_inputc_nbasin(error)
        if (allocated(error)) return

        ! Init statesc
        if (com%filenames%states /= '') then
            call self%init_statesc%config_states_from_file( &
                com%filenames%states &
            )
        else
            call self%init_statesc%set_default_states( &
                self%basin_tree%nbasin, self%basin_tree%ngw_reservoir &
            )
        endif

        call self%check_statesc_nbasin(error)
        if (allocated(error)) return

        ! If any, frame the observation values
        call self%limit_observations()

        ! Init optic
        call self%optic%init(com%opt)

        ! Init forecastc
        call self%forecastc%init(com%forecast)

        ! Init simulation options
        call self%sim_opts%init( &
            com%name, &
            com%starting_date, &
            com%spinup, &
            self%inputc%rainfall%dates%date_sec, &
            error &
        )
        if (allocated(error)) return
    end subroutine

    subroutine model_dump_to_toml(self, file_toml, sim_opts, basin_tree)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: file_toml
        type(simulation_options), intent(in) :: sim_opts
        type(tree), intent(in) :: basin_tree

        type(common_record) :: com
        type(basin_record) :: bas

        com%name = sim_opts%name
        com%starting_date = sim_opts%starting_date
        com%spinup = sim_opts%spinup_opts
        com%input_fmt = self%inputc%fmt
        com%output_fmt = self%output_fmt
        com%filenames = self%inputc%filenames
        com%opt = self%optic%opt
        com%forecast = self%forecastc%fcast

        bas%basin_tree = basin_tree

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
        call sim%outputc%write_riverflow(name, sim%basin_tree)
        name = trim(dir)//'/watertable.csv'
        call sim%outputc%write_watertable(name, sim%basin_tree)

        if (self%output_fmt%states) then
            name = trim(dir)//'/final_states.csv'
            call sim%outputc%write_states(name)
        endif

        if (self%output_fmt%budget) then
            dir2 = trim(dir)//'/budget'
            call create_directory(dir2, error)
            if (allocated(error)) return

            call sim%outputc%write_budget(dir2, sim%basin_tree)
        endif

        if (self%output_fmt%criteria) then
            name = trim(dir)//'/criteria_watertable.csv'
            call write_criteria_watertable( &
                name, sim%outputc%crit_gw &
            )
            name = trim(dir)//'/criteria_riverflow.csv'
            call write_criteria_riverflow( &
                name, sim%outputc%crit_river &
            )
        endif

        if (self%output_fmt%parameters) then
            name = trim(dir)//'/parameters.csv'
            call write_parameters(name, sim%basin_tree)
        endif

        if (self%output_fmt%toml) then
            name = trim(dir)//"/parameters.toml"
            call self%dump_to_toml(name, sim%sim_opts, sim%basin_tree)
        endif
    
    end subroutine

    subroutine write_outputs_from_toml(self, sim, error)
        class(model), intent(inout) :: self
        class(simulation), intent(inout) :: sim
        type(error_type), allocatable, intent(out) :: error

        character(len=:), allocatable :: name
        character(len=1000) :: dir
        character(len=1000) :: dir2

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

                name = trim(dir)//'/criteria_optimization_watertable.csv'
                call write_criteria(name, sim%outputc%crit_opti_gw)
                name = trim(dir)//'/criteria_optimization_riverflow.csv'
                call write_criteria( &
                    name, sim%outputc%crit_opti_river &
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

        type(output_control) :: outputc
        type(input_control) :: inputc

        inputc = self%inputc

        call inputc%apply_meteo_weights(self%basin_tree, error)
        if (allocated(error)) return
        call inputc%set_deltat()

        ! Init ouputc 
        call outputc%init( &
            inputc%rainfall%ntimestep, &
            inputc%rainfall%dates%date, &
            self%basin_tree &
        )

        call sim%init(self%sim_opts, inputc, outputc, self%basin_tree)
        call sim%run(self%init_statesc)
        call sim%set_criteria()
        call sim%set_final_states()
    end subroutine

    subroutine run_optimization(self, sim, error, opt)
        !! Optimize the model parameters using the Rosenbrock algorithm
        !! (Rosenbrock, 1960)
        class(model), intent(inout) :: self
        class(simulation), intent(out) :: sim
        type(error_type), allocatable, intent(out) :: error
        type(optimization), intent(in), optional :: opt

        type(output_control) :: outputc
        type(input_control) :: inputc
        type(optimization) :: opt_save

        inputc = self%inputc

        call inputc%apply_meteo_weights(self%basin_tree, error)
        if (allocated(error)) return
        call inputc%set_deltat()

        call outputc%init( &
            self%inputc%rainfall%ntimestep, &
            self%inputc%rainfall%dates%date, &
            self%basin_tree &
        )
        select type (sim)
        class is(opti_simulation)
            call sim%init(self%sim_opts, inputc, outputc, self%basin_tree)
            if (present(opt)) then
                opt_save = self%optic%opt
                call self%optic%init(opt)
            endif
            call self%optic%optimize(sim, self%init_statesc, error)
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
        type(forecast_options), intent(in), optional :: fcast

        type(input_control) :: inputc
        type(input_control) :: inputc_ntimestep
        type(output_control) :: outputc
        type(forecast_options) :: fcast_save
        type(states_control) :: statesc

        if (present(fcast)) then
            fcast_save = self%forecastc%fcast
            call self%forecastc%init(fcast)
        endif

        inputc = self%inputc

        select type(sim)
        class is (forecast_simulation)
            call inputc%set_deltat()

            call self%forecastc%config_forecast( &
                inputc, self%basin_tree, error &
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

            call inputc%apply_meteo_weights(self%basin_tree, error)
            if (allocated(error)) return

            call self%init_inputc_fcast(inputc_ntimestep, &
                self%forecastc%ntimestep, self%forecastc%dates)
            if (allocated(error)) return
            inputc = inputc + inputc_ntimestep

            ! On construit outputc de 1 à n + ntimestep
            call outputc%init(size(inputc%rainfall%dates), &
                inputc%rainfall%dates%date, self%basin_tree)

            call sim%init(self%sim_opts, inputc, outputc, self%basin_tree)

            call statesc%allocate_states( &
                self%basin_tree%nbasin, &
                self%basin_tree%ngw_reservoir &
            )

            call self%forecastc%get_emission_states(sim, self%init_statesc, statesc)
            call self%forecastc%emit_ensemble_forecast(sim, statesc, error)
            if (allocated(error)) return

            if (self%forecastc%fcast%correction == 'halflife') then
                call self%forecastc%output_correction_halflife( &
                    sim%outputc%riverflow%data(self%forecastc%iemission, :), &
                    sim%fcast_outputc%riverflow, &
                    self%inputc%riverobs, &
                    sim%basin_tree%basins(:)%forecast%river%halflife &
                )

                call self%forecastc%output_correction_halflife( &
                    sim%outputc%watertable%data(self%forecastc%iemission, :), &
                    sim%fcast_outputc%watertable, &
                    self%inputc%groundwaterobs, &
                    sim%basin_tree%basins(:)%forecast%groundwater%halflife &
                )
            endif

            sim%fcast = self%forecastc%fcast
            if (present(fcast)) then
                call self%forecastc%init(fcast_save)
            endif
        end select
    end subroutine

    subroutine init_inputc_fcast(self, inputc, ntimestep, dates)
        class(model), intent(inout) :: self
        type(input_control), intent(out) :: inputc
        integer, intent(in) :: ntimestep
        type(my_date), intent(in) :: dates(:)

        call inputc%init( &
            self%inputc%fmt, self%basin_tree%nbasin &
        )
        call inputc%rainfall%init( &
            inputc%nbasin, self%inputc%fmt%starting_date, &
            self%inputc%fmt%tstep%delta_sec &
        )
        call inputc%rainfall%allocate_from_integer(ntimestep)
        inputc%rainfall%dates(:) = dates(:)

        call inputc%pet%init( &
            inputc%nbasin, self%inputc%fmt%starting_date, &
            self%inputc%fmt%tstep%delta_sec &
        )
        call inputc%pet%allocate_from_integer(ntimestep)
        inputc%pet%dates(:) = dates(:)

        if (allocated(self%inputc%snow%data)) then
            call inputc%snow%init( &
                inputc%nbasin, self%inputc%fmt%starting_date, &
                self%inputc%fmt%tstep%delta_sec &
            )
            call inputc%snow%allocate_from_integer(ntimestep)
            inputc%snow%dates(:) = dates(:)
        endif

        if (allocated(self%inputc%temperature%data)) then
            call inputc%temperature%init( &
                inputc%nbasin, self%inputc%fmt%starting_date, &
                self%inputc%fmt%tstep%delta_sec &
            )
            call inputc%temperature%allocate_from_integer(ntimestep)
            inputc%temperature%dates(:) = dates(:)
        endif

        if (allocated(self%inputc%riverpumping%data)) then
            call inputc%riverpumping%init( &
                inputc%nbasin, self%inputc%fmt%starting_date, &
                self%inputc%fmt%tstep%delta_sec &
            )
            call inputc%riverpumping%allocate_from_integer(ntimestep)
            inputc%riverpumping%dates(:) = dates(:)
        endif

        if (allocated(self%inputc%groundwaterpumping%data)) then
            call inputc%groundwaterpumping%init( &
                inputc%nbasin, self%inputc%fmt%starting_date, &
                self%inputc%fmt%tstep%delta_sec &
            )
            call inputc%groundwaterpumping%allocate_from_integer(ntimestep)
            inputc%groundwaterpumping%dates(:) = dates(:)
        endif
        call inputc%set_deltat()
    end subroutine
end module

