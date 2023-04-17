module mod_main
    use tomlf, only: toml_error, toml_context
    use serde_error

    use mod_common_record
    use mod_basin_record

    use mod_inputs_control
    use mod_outputs_control
    use mod_opti_control

    use mod_simulation

    implicit none

    type(common_record) :: com
    type(basin_record) :: bas

    type(input_control) :: inputc
    type(output_control) :: outputc

    type(simulation) :: sim

contains

    subroutine init_model(file_toml, error)
        character(len=*), intent(in) :: file_toml

        type(error_type), allocatable, intent(out) :: error
        type(toml_context) :: context

        call com%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%basin_tree%init(com%filenames%tree, error)
        if (allocated(error)) return

        call bas%basin_tree%config(error)
        if (allocated(error)) return

        call bas%load(trim(file_toml), context, error)
        if (allocated(error)) return

        call bas%basin_tree%set_ngw_reservoir()

        call inputc%init(com, bas%basin_tree, error)
        if (allocated(error)) return

        call outputc%init(com%name, rainfall%ntimesteps, bas%basin_tree)

        call sim%init(rainfall, pet, bas%basin_tree)
    end subroutine init_model

    subroutine optimize_model(error)
        type(error_type), allocatable, intent(out) :: error
        call optimize(sim, com%opt, error)
        if (allocated(error)) return
    end subroutine optimize_model

    subroutine run_model()
        call sim%run()
    end subroutine run_model

    subroutine flush_model()
        call outputc%write_outputs(sim%basin_tree)
    end subroutine flush_model

end module mod_main