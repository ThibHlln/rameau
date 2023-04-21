module mod_main
    use tomlf, only: toml_error, toml_context
    use serde_error

    use mod_common_record
    use mod_basin_record

    use mod_inputs_control, only : rainfall
    use mod_opti_control

    use mod_simulation_control

    implicit none

    type(common_record) :: com
    type(basin_record) :: bas

    type(input_control) :: inputc
    type(output_control) :: outputc
    type(opti_control) :: optic
    type(simulation_control) :: simc

    type(error_type), allocatable :: error

contains

    subroutine init_model(file_toml)
        character(len=*), intent(in) :: file_toml

        type(toml_context) :: context

        if (allocated(error)) deallocate(error)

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

        call simc%init(bas%basin_tree)
    end subroutine init_model

    subroutine optimize_model()
        if (allocated(error)) deallocate(error)
        call optic%init(simc%sim%basin_tree%nbasin)
        call optimize(simc%sim, com%opt, error)
        if (allocated(error)) return
        call optic%set_criteria()
    end subroutine optimize_model

    subroutine run_model()
        call simc%sim%run()
        call simc%set_criteria()
    end subroutine run_model

    subroutine flush_model()
        call outputc%write_outputs(simc%sim%basin_tree)
    end subroutine flush_model

end module mod_main