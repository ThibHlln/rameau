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
        procedure :: load_from_toml => model_load_from_toml
        procedure :: model_load_from_toml
        procedure :: create_simulation
        procedure :: run_simulation
        procedure :: run_optimization
        procedure :: run_forecast
        procedure :: main_optim
        procedure :: estimate_halflife_error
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

    subroutine model_load_from_toml(self, file_toml, error)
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
        class(simulation), intent(out) :: sim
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
                any(w%forecast%river%halflife_estimation) .or. &
                any(w%forecast%groundwater%halflife_estimation) &
            ) then
                ! Size 2 for 2nd dimension for river flows and groundwater levels
                allocate(val(sim%watershed_tree%nwatershed, 2))
                call self%main_optim(sim%fcast, val, error)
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

    subroutine estimate_halflife_error(self, fcast, val, mean2, error)
        class(model), intent(inout) :: self
        type(forecast_settings), intent(in) :: fcast
        real, intent(in) :: val(:, :)
        real, intent(out) :: mean2(:, :)
        type(toml_error), allocatable, intent(out) :: error

        type(forecast_simulation) :: sim
        type(states_collection) :: statesc
        logical, allocatable :: mask(:, :)

        integer :: i, istart, iend

        ! Allocate for computing error criteria
        allocate(mask(fcast%ntimestep, self%watershed_tree%nwatershed))

        ! Initialization of mean2 to 0.
        mean2 = 0.

        ! First initilazation of simulation
        call sim%init_forecast( &
            fcast, self%sim_opts, self%inputc, self%init_statesc, &
            self%watershed_tree, self%output_opts, error &
        )
        if (allocated(error)) return

        ! Allocate only one member for year_members
        if (allocated(sim%year_members)) deallocate(sim%year_members)
        allocate(sim%year_members(1))

        ! Spinup and init to zero
        call sim%outputc%init_to_zeros()
        sim%local_run => local_run_standard
        call sim%apply_spinup(sim%init_states, statesc)
        call sim%set_states(statesc, sim%sim_opts%istarting_date - 1)

        ! For each time step, emit a forecast
        do i = sim%sim_opts%istarting_date, fcast%iemission - 1
            ! Set the current date as emission date
            sim%fcast%emission_date = self%inputc%rainfall%dates(i + 1)
            ! No quantiles
            sim%fcast%quantiles_output = .false.
            ! Reinit iemission with new emission date
            call sim%fcast%set_iemission( &
                self%inputc%rainfall%dates%date_sec, error &
            )
            if (allocated(error)) return

            ! Only one member corresponding to the current year
            sim%year_members(1) = sim%fcast%emission_date%date%getYear()

            ! Run one time step
            call sim%run_strahler(i, i)
            call sim%get_states(statesc, i)

            ! Update each watershed
            associate(w => sim%watershed_tree%watersheds%forecast)
            where(w%river%halflife_estimation) &
                w%river%halflife = val(:, 1)
            where(w%groundwater%halflife_estimation) &
                w%groundwater%halflife = val(:, 2)
            end associate

            ! Emit ensemble states with only one member
            call sim%emit_ensemble_forecast(statesc)
            ! Correction with halflife paramter
            call sim%output_correction()
            ! Set previous states for next time step
            call sim%set_states(statesc, i)

            ! Start and end of forecast
            istart = sim%fcast%iemission
            iend = istart + sim%fcast%ntimestep

            ! Compute the metric for river flow
            if (allocated(sim%inputc%riverobs%data)) then
                associate( &
                    odata => sim%inputc%riverobs%data(istart:iend, :), &
                    sdata => sim%fcast_outputc%riverflow(1)%data(:, :) &
                )

                mask = .true.
                where(odata == sim%inputc%riverobs%nodata) mask = .false.
                where(sdata == sim%inputc%riverobs%nodata) mask = .false.

                ! Sum of mean error
                mean2(:, 1) = mean2(:, 1) + sum((sdata - odata)**2, dim=1, mask=mask) / &
                    max(1, count(mask=mask, dim=1))
                end associate
            end if

            if (allocated(sim%inputc%groundwaterobs%data)) then
                ! Compute the metric for groundwater levels
                associate( &
                    odata => sim%inputc%groundwaterobs%data(istart:iend, :), &
                    sdata => sim%fcast_outputc%watertable(1)%data(:, :) &
                )

                mask = .true.
                where(odata == sim%inputc%groundwaterobs%nodata) mask = .false.
                where(sdata == sim%inputc%groundwaterobs%nodata) mask = .false.

                ! Sum of mean error
                mean2(:, 2) = mean2(:, 2) + sum((sdata - odata)**2, dim=1, mask=mask) / &
                    max(1, count(mask=mask, dim=1))
                end associate
            end if
        end do

        ! RMSE
        mean2 = sqrt(mean2 / (fcast%iemission - sim%sim_opts%istarting_date))
    end subroutine

    subroutine main_optim(self, fcast, dur_opt, error)
        class(model), intent(inout) :: self
        type(forecast_settings), intent(in) :: fcast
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
        dur_max = 4. * fcast%ntimestep
        dur_min = 0.25
        err_mini = 1.e10
        val = 1e-4

        ! Run 0
        call self%estimate_halflife_error(fcast, val, mean2, error)
        if (allocated(error)) return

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
                call self%estimate_halflife_error(fcast, val, mean2, error)

                ! Keep the best values
                where(mean2 < err_mini)
                    err_mini = mean2
                    dur_opt = val
                end where
                print*, iex, err_mini
            enddo
        enddo
    end subroutine
end module

