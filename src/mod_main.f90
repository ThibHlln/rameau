module mod_main
    use tomlf, only: toml_error, toml_context
    use datetime_module

    use serde_error

    use mod_common_record
    use mod_basin_record

    use mod_simulation
    use mod_opti_simulation
    use mod_opti_control, only: optimize
    use mod_forecast_control

    use mod_input_control

    implicit none

    type(common_record) :: com
    type(basin_record) :: bas

    type(error_type), allocatable, target :: error

    type(opti_simulation) :: sim
    type(forecast_control) :: forecastc
    type(input_control) :: inputc
    type(output_control), target :: outputc

contains

    subroutine load_model_from_toml(file_toml)
        !! Load all the model options and parameters from the configuration file
        character(len=*), intent(in) :: file_toml

        type(toml_context) :: context

        if (allocated(error)) deallocate(error)

        call com%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%basin_tree%config_from_file(com%filenames%tree, error)
        if (allocated(error)) return

        call bas%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%basin_tree%set_ngw_reservoir()
    end subroutine load_model_from_toml

    subroutine update_toml(old_file, new_file)
        character(len=1024), intent(in) :: old_file
        character(len=1024), intent(in) :: new_file
        integer :: i

        if (allocated(error)) deallocate(error)

        call load_model_from_toml(trim(old_file))
        if (allocated(error)) return
        call write_toml(new_file, com, bas)
    end subroutine update_toml

    subroutine init_model()
        !! Initialize the model with the loaded parameters and the model inputs.
        if (allocated(error)) deallocate(error)

        call inputc%init(com%input_fmt, bas%basin_tree%nbasin)
        call inputc%read_meteo_from_files(com%filenames, error)
        if (allocated(error)) return
        call inputc%apply_meteo_weights(bas%basin_tree, error)
        if (allocated(error)) return
        call inputc%read_observation_from_files(com%filenames, error)
        if (allocated(error)) return

        call outputc%init(&
            com%name, &
            inputc%rainfall%ntimestep, &
            inputc%rainfall%dates, &
            bas%basin_tree &
        )

        call sim%init(inputc, outputc, bas%basin_tree, error)
        if (allocated(error)) return
    end subroutine init_model

    subroutine reset_model()
        nullify(sim%inputc)
        nullify(sim%outputc)
    end subroutine reset_model

    subroutine run_model()
        !! Run the model and compute the performance criteria
        character(len=1024) :: fmt

        if (allocated(error)) deallocate(error)

        if (.not. associated(sim%inputc)) then
            write(fmt, *)"Error: simulation needs to be initialized."
            call fatal_error(error, trim(fmt))
            return
        endif
        call sim%run()
    end subroutine run_model

    subroutine write_model_outputs()
        !! Write outputs in the model output directory
        if (allocated(error)) deallocate(error)
        call sim%outputc%write_outputs(sim%basin_tree, error)

        if (com%output_fmt%budget) then
            call sim%outputc%write_budget(sim%basin_tree, error)
        endif
        if (allocated(error)) return

        call write_all_criteria()
    end subroutine write_model_outputs

    subroutine write_all_criteria()
        if (com%output_fmt%criteria) then
            if (allocated(error)) deallocate(error)
            call sim%set_criteria()
            call sim%outputc%write_criteria(sim%outputc%crit_gw, error)
            if (allocated(error)) return
            call sim%outputc%write_criteria(sim%outputc%crit_river, error)
            if (allocated(error)) return
        endif
    end subroutine write_all_criteria

    subroutine optimize_model()
        !! Optimize the model parameters using the Rosenbrock algorithm
        !! (Rosenbrock, 1960)
        if (allocated(error)) deallocate(error)
        call optimize(sim, com%opt, error)
        if (allocated(error)) return

        call sim%outputc%write_optimized_toml(sim%basin_tree, com, bas, error)
        if (allocated(error)) return
        call write_all_criteria()
    end subroutine optimize_model

    subroutine forecast_model()
        !! Perform a forecast with the model
        real, allocatable :: states(:, :)
        character(len=1024) :: fmt

        allocate( &
            states(bas%basin_tree%nbasin, 5 + bas%basin_tree%ngw_reservoir) &
        )

        if (.not. associated(sim%inputc)) then
            write(fmt, *)"Error: simulation needs to be initialized."
            call fatal_error(error, trim(fmt))
            return
        endif

        if (allocated(error)) deallocate(error)
        call forecastc%init( &
            com%forecast, sim%inputc, sim%basin_tree, com%name, error &
        )
        if (allocated(error)) return

        call forecastc%get_emission_states(states)

        call forecastc%emit_ensemble_forecast(states, error)
        if (allocated(error)) return
    end subroutine forecast_model

    subroutine write_forecast_outputs()
        if (allocated(error)) deallocate(error)
        call forecastc%write_forecast_outputs(error)
        if (allocated(error)) return
    end subroutine write_forecast_outputs

end module mod_main