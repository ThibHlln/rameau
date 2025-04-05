module mod_toml_utils

    use mod_files
    use mod_input_format
    use mod_output_format
    use mod_simulation_settings
    use mod_optimization_settings
    use mod_forecast_settings
    use mod_tree

    use mod_common_record
    use mod_watershed_record

    use mod_keywords

    implicit none

contains

    subroutine to_toml( &
        file_toml, &
        filenames, &
        input_fmt, &
        output_fmt, &
        sim_opts, &
        opt_opts, &
        fcast_opts, &
        watershed_tree &
    )
        character(len=*), intent(in) :: file_toml
        type(files), intent(in) :: filenames
        type(input_format), intent(in) :: input_fmt
        type(output_format), intent(in) :: output_fmt
        type(simulation_settings), intent(in) :: sim_opts
        type(optimization_settings), intent(in) :: opt_opts
        type(forecast_settings), intent(in) :: fcast_opts
        type(tree), intent(in) :: watershed_tree

        type(common_record) :: com
        type(watershed_record) :: bas

        type(keywords) :: kw

        call kw%init_keywords()

        com%kw = kw

        com%name = sim_opts%name
        com%starting_date = sim_opts%starting_date
        com%spinup = sim_opts%spinup_opts
        com%input_fmt = input_fmt
        com%output_fmt = output_fmt
        com%filenames = filenames
        com%opt = opt_opts
        com%forecast = fcast_opts

        bas%watershed_tree = watershed_tree
        bas%kw = kw

        call dump_bas_and_com(file_toml, com, bas)
    end subroutine

    subroutine dump_bas_and_com(file_toml, com, bas)
        character(len=*), intent(in) :: file_toml

        type(common_record), intent(inout) :: com
        type(watershed_record), intent(inout) :: bas

        integer :: iul

        open(file=trim(file_toml), action='write', newunit=iul)
        call com%dump(iul)
        call bas%dump_watershed(iul)
        close(iul)
    end subroutine
end module