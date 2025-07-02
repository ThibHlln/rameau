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
module mod_model
    use stdlib_kinds, only: i8 => int64
    use tomlf
    use mod_keywords
    use mod_c_interface, only: c_setlocale

    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation

    use mod_tree

    use mod_input_collection
    use mod_output_collection
    use mod_states_collection

    use mod_common_record
    use mod_watershed_record

    use mod_spinup_settings
    use mod_forecast_settings
    use mod_optimization_settings
    use mod_simulation_settings
    use mod_output_settings

    use mod_my_date
    use mod_toml_utils

    implicit none

    type :: model
        type(tree) :: watershed_tree
        type(input_collection) :: inputc
        type(states_collection) :: init_statesc
        type(simulation_settings) :: sim_opts
        type(forecast_settings) :: fcast_opts
        type(optimization_settings) :: opti_opts
        type(output_settings) :: output_opts
        type(toml_error), allocatable :: error
    contains
        procedure :: limit_observations
        procedure :: load_from_toml => from_toml
        procedure, private :: from_toml
        procedure :: create_simulation
        procedure :: run_simulation
        procedure :: run_optimization
        procedure :: run_forecast
    end type

contains

    subroutine load_bas_and_com(file_toml, com, bas, context, error)
        character(len=*), intent(in) :: file_toml
        type(toml_context), intent(inout) :: context
        type(common_record), intent(inout) :: com
        type(watershed_record), intent(inout) :: bas
        type(toml_error), allocatable, intent(out) :: error

        call com%check_table(trim(file_toml), error)
        if (allocated(error)) return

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

        call bas%watershed_tree%set_default_meteo()
        call bas%watershed_tree%set_default_obslim()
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

    subroutine from_toml(self, file_toml, error)
        class(model), intent(inout) :: self
        character(len=*), intent(in) :: file_toml
        type(toml_error), allocatable, intent(out) :: error

        type(common_record) :: com
        type(watershed_record) :: bas

        type(toml_context) :: context

        type(keywords) :: kw

        call c_setlocale()

        call kw%init_keywords()

        com%kw = kw
        bas%kw = kw

        call load_bas_and_com(file_toml, com, bas, context, error)
        if (allocated(error)) return

        self%output_opts = com%output_opts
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
        call self%watershed_tree%set_max_array_sizes()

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

        self%opti_opts = com%opt
        self%fcast_opts = com%forecast

        ! Init simulation options
        call self%sim_opts%init( &
            com%name, com%starting_date, com%spinup &
        )
        if (allocated(error)) return
    end subroutine

    subroutine create_simulation(self, sim, error, sim_opt)
        class(model), intent(inout) :: self
        class(simulation), intent(out) :: sim
        type(toml_error), allocatable, intent(out) :: error
        type(simulation_settings), intent(in), optional :: sim_opt

        type(simulation_settings) :: sim_opt2

        if (present(sim_opt)) then
            sim_opt2 = sim_opt
        else
            sim_opt2 = self%sim_opts
        endif

        ! Init simulation
        call sim%init_simulation( &
            sim_opt2, self%inputc, self%init_statesc, &
            self%watershed_tree, self%output_opts, error &
        )
        ! Force all the states to be set to 0.
        call sim%set_states(self%init_statesc, 0)
        if (allocated(error)) return
    end subroutine

    subroutine run_simulation(self, sim, error, sim_opt)
        class(model), intent(inout) :: self
        class(simulation), intent(out) :: sim
        type(toml_error), allocatable, intent(out) :: error
        type(simulation_settings), intent(in), optional :: sim_opt

        type(simulation_settings) :: sim_opt2

        if (present(sim_opt)) then
            sim_opt2 = sim_opt
        else
            sim_opt2 = self%sim_opts
        endif

        ! Init simulation
        call self%create_simulation(sim, error, sim_opt2)
        if (allocated(error)) return

        ! Run simulation
        call sim%super_run()
        call sim%set_metrics()
        call sim%set_final_states()
    end subroutine

    subroutine run_optimization(self, sim, error, opt)
        !! Optimize the model parameters using the Rosenbrock algorithm
        !! (Rosenbrock, 1960)
        class(model), intent(inout) :: self
        class(simulation), intent(out) :: sim
        type(toml_error), allocatable, intent(out) :: error
        type(optimization_settings), intent(in), optional :: opt

        type(optimization_settings) :: opt2

        if (present(opt)) then
            opt2 = opt
        else
            opt2 = self%opti_opts
        endif

        select type (sim)
        class is(opti_simulation)
            ! Init simulation
            call sim%init_opti( &
                opt2, self%sim_opts, self%inputc, self%init_statesc, &
                self%watershed_tree, self%output_opts, error &
            )
            if (allocated(error)) return
            
            ! Optimize
            call sim%optimize(error)
            if (allocated(error)) return
        end select
    end subroutine 

    subroutine run_forecast(self, sim, error, fcast)
        class(model), intent(inout) :: self
        class(simulation), intent(inout) :: sim
        type(toml_error), allocatable, intent(out) :: error
        type(forecast_settings), intent(in), optional :: fcast

        type(forecast_settings) :: fcast2
        type(states_collection) :: statesc

        real, allocatable :: val(:, :)

        if (present(fcast)) then
            fcast2 = fcast ! provided
        else
            fcast2 = self%fcast_opts ! model
        endif

        select type(sim)
        class is (forecast_simulation)

            ! Init simulation
            call sim%init_forecast( &
                fcast2, self%sim_opts, self%inputc, self%init_statesc, &
                self%watershed_tree, self%output_opts, error &
            )
            if (allocated(error)) return

            ! If optimization of halflife parameter
            associate(w => sim%watershed_tree%watersheds)
            if ( &
                (any(w%forecast%river%halflife_estimation) .or. &
                any(w%forecast%groundwater%halflife_estimation)) &
                .and. (sim%fcast%correction == 'halflife') &
            ) then
                ! Size 2 for 2nd dimension for river flows and groundwater levels
                allocate(val(sim%watershed_tree%nwatershed, 2))
                call sim%main_optim(val, error)
                if (allocated(error)) return

                where(w%forecast%river%halflife_estimation) &
                    w%forecast%river%halflife = val(:, 1)
                where(w%forecast%groundwater%halflife_estimation) &
                    w%forecast%groundwater%halflife = val(:, 2)
            end if
            end associate

            ! Resume forecast
            call sim%get_emission_states(statesc)
            call sim%emit_ensemble_forecast(statesc)
            call sim%output_correction()
        end select
    end subroutine
end module

