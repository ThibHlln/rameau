module mod_model
    use tomlf
    use iso_c_binding, only : c_int16_t, c_null_char

    use mod_simulation
    use mod_opti_simulation
    use mod_tree
    use mod_output_format
    use mod_input_control
    use mod_output_control
    use mod_opti_control
    use mod_forecast_control
    use mod_common_record
    use mod_basin_record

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
        character(len=:), allocatable :: name
        type(files) :: filenames
        type(tree) :: basin_tree
        type(output_format) :: output_fmt
        type(input_control) :: inputc
        type(opti_control) :: optic
        type(forecast_control) :: forecastc
    contains
        procedure :: load_from_toml
        procedure :: dump_to_toml
        procedure :: write_outputs_from_toml
        procedure :: run_simulation
        procedure :: run_optimization
        procedure :: run_optimization_from_toml
        procedure :: run_forecast
        procedure :: run_forecast_from_toml
    end type

contains

    subroutine create_directory(yname, error)
        character(len=*), intent(in) :: yname
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        logical :: ex

        inquire(directory=trim(yname), exist=ex)

        if (.not. ex) then
            i = mkdir(yname//C_NULL_CHAR, int(o'770', c_int16_t))
            if (i /= 0) then
                call fatal_error(error, "Cannot create "//trim(yname)//" directory")
                return
            endif
        endif
    end subroutine 

    subroutine update_toml(old_file, new_file, error)
        character(len=1024), intent(in) :: old_file
        character(len=1024), intent(in) :: new_file
        type(error_type), allocatable, intent(out) :: error

        type(common_record) :: com
        type(basin_record) :: bas

        type(toml_context) :: context

        call load_bas_and_com(trim(old_file), com, bas, context, error)
        if (allocated(error)) return
        call dump_bas_and_com(trim(new_file), com, bas)
    end subroutine update_toml

    subroutine load_bas_and_com(file_toml, com, bas, context, error)
        character(len=*), intent(in) :: file_toml
        type(toml_context), intent(inout) :: context
        type(common_record), intent(inout) :: com
        type(basin_record), intent(inout) :: bas
        type(error_type), allocatable, intent(out) :: error

        call com%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%basin_tree%config_from_file(com%filenames%tree, error)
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

    subroutine load_from_toml(self, file_toml, error)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: file_toml
        type(error_type), allocatable, intent(out) :: error

        type(common_record) :: com
        type(basin_record) :: bas

        type(toml_context) :: context

        call load_bas_and_com(file_toml, com, bas, context, error)
        if (allocated(error)) return

        ! Init inputc and load from files
        call self%inputc%init(com%input_fmt, bas%basin_tree%nbasin)
        call self%inputc%read_meteo_from_files(com%filenames, error)
        if (allocated(error)) return
        call self%inputc%apply_meteo_weights(bas%basin_tree, error)
        if (allocated(error)) return
        call self%inputc%read_observation_from_files(com%filenames, error)
        if (allocated(error)) return

        ! Init optic
        call self%optic%init(com%opt)

        ! Init forecastc
        call self%forecastc%init(com%forecast)

        self%basin_tree = bas%basin_tree
        self%name = com%name
        self%filenames = com%filenames
        self%output_fmt = com%output_fmt
    end subroutine

    subroutine dump_to_toml(self, file_toml, basin_tree)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: file_toml
        type(tree), intent(in) :: basin_tree

        type(common_record) :: com
        type(basin_record) :: bas

        integer :: iul

        com%name = self%name
        com%input_fmt = self%inputc%fmt
        com%output_fmt = self%output_fmt
        com%filenames = self%filenames
        com%opt = self%optic%opt
        com%forecast = self%forecastc%fcast

        bas%basin_tree = basin_tree

        call dump_bas_and_com(file_toml, com, bas)
    end subroutine

    subroutine write_outputs_from_toml(self, sim, error)
        class(model), intent(inout) :: self
        class(simulation), intent(inout) :: sim
        type(error_type), allocatable, intent(out) :: error

        character(len=:), allocatable :: name
        character(len=1000) :: dir
        character(len=1000) :: dir2

        write(dir, '("outputs-", A)') trim(sim%name)

        call create_directory(dir, error)
        if (allocated(error)) return

        name = trim(dir)//'/riverflow.csv'
        call sim%outputc%write_riverflow(name, sim%basin_tree)
        name = trim(dir)//'/watertable.csv'
        call sim%outputc%write_watertable(name, sim%basin_tree)

        if (self%output_fmt%budget) then
            dir2 = trim(dir)//'/budget'
            call create_directory(dir2, error)
            if (allocated(error)) return

            call sim%outputc%write_budget(dir2, sim%basin_tree)
        endif

        if (self%output_fmt%criteria) then
            name = trim(dir)//'/criteria_watertable.csv'
            call sim%outputc%write_criteria_watertable( &
                name, sim%outputc%crit_gw &
            )
            name = trim(dir)//'/criteria_riverflow.csv'
            call sim%outputc%write_criteria_riverflow( &
                name, sim%outputc%crit_river &
            )
        endif

        if (self%output_fmt%parameters) then
            name = trim(dir)//'/parameters.csv'
            call sim%outputc%write_parameters(name, sim%basin_tree)
        endif

        if (self%output_fmt%toml) then
            write(name, *) trim(dir)//"/parameters.toml"
            call self%dump_to_toml(dir, sim%basin_tree)
        endif

        if (self%optic%opt%maxit > 0) then
            if (self%optic%opt%output_fmt%criteria) then
                name = trim(dir)//'/criteria_optimization_watertable.csv'
                call sim%outputc%write_criteria(name, sim%outputc%crit_opti_gw)
                name = trim(dir)//'/criteria_optimization_riverflow.csv'
                call sim%outputc%write_criteria( &
                    name, sim%outputc%crit_opti_river &
                )
            endif
        endif

        if (self%forecastc%fcast%forecast) then
            dir2 = trim(dir)//'/forecast'
            call create_directory(dir2, error)
            if (allocated(error)) return

            call self%forecastc%write_forecast(dir2, sim, error)
            if (allocated(error)) return
        endif
    end subroutine

    subroutine run_optimization_from_toml(self, sim, error)
        class(model), intent(inout) :: self
        type(opti_simulation), intent(inout) :: sim
        type(error_type), allocatable, intent(out) :: error

        if (self%optic%opt%maxit > 0) then
            call self%run_optimization(self%name, sim, error)
            if (allocated(error)) return
        endif
    end subroutine

    subroutine run_forecast_from_toml(self, sim, error)
        class(model), intent(inout) :: self
        class(simulation), intent(inout) :: sim
        type(error_type), allocatable, intent(out) :: error

        if (self%forecastc%fcast%forecast) then
            call self%run_forecast(self%name, sim, error)
            if (allocated(error)) return
        endif
    end subroutine

    subroutine run_simulation(self, name, sim)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: name
        class(simulation), intent(out) :: sim

        type(output_control) :: outputc
        character(len=1024) :: fmt

        ! Init ouputc 
        call outputc%init( &
            self%inputc%rainfall%ntimestep, &
            self%inputc%rainfall%dates, &
            self%basin_tree &
        )

        call sim%init(name, self%inputc, outputc, self%basin_tree)
        call sim%run()
        call sim%set_criteria()
    end subroutine

    subroutine run_optimization(self, name, sim, error)
        !! Optimize the model parameters using the Rosenbrock algorithm
        !! (Rosenbrock, 1960)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(opti_simulation), intent(out) :: sim
        type(error_type), allocatable, intent(out) :: error

        type(output_control) :: outputc

        call outputc%init( &
            self%inputc%rainfall%ntimestep, &
            self%inputc%rainfall%dates, &
            self%basin_tree &
        )
        call sim%init(name, self%inputc, outputc, self%basin_tree)
        call self%optic%optimize(sim, error)
        if (allocated(error)) return
    end subroutine 

    subroutine run_forecast(self, name, sim, error)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(simulation), intent(out) :: sim
        type(error_type), allocatable, intent(out) :: error

        real, allocatable :: states(:, :)

        type(input_control) :: inputc
        type(output_control) :: outputc

        inputc = self%inputc

        call self%forecastc%config_forecast( &
            inputc, outputc, &
            self%basin_tree, &
            error &
        )
        if (allocated(error)) return
        call sim%init(name, inputc, outputc, self%basin_tree)

        allocate( &
            states(self%basin_tree%nbasin, 5 + self%basin_tree%ngw_reservoir) &
        )
        call self%forecastc%get_emission_states(sim, states)
        call self%forecastc%emit_ensemble_forecast(sim, states, error)
        if (allocated(error)) return
    end subroutine
end module mod_model

