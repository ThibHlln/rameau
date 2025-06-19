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
module mod_toml_utils

    use mod_files
    use mod_input_format
    use mod_output_settings
    use mod_simulation_settings
    use mod_optimization_settings
    use mod_forecast_settings
    use mod_tree

    use mod_common_record
    use mod_watershed_record
    use tomlf_error, only: toml_error

    use mod_keywords

    implicit none

contains

    subroutine to_toml( &
        file_toml, &
        filenames, &
        input_fmt, &
        output_opts, &
        sim_opts, &
        opt_opts, &
        fcast_opts, &
        watershed_tree, &
        error &
    )
        character(len=*), intent(in) :: file_toml
        type(files), intent(in) :: filenames
        type(input_format), intent(in) :: input_fmt
        type(output_settings), intent(in) :: output_opts
        type(simulation_settings), intent(in) :: sim_opts
        type(optimization_settings), intent(in) :: opt_opts
        type(forecast_settings), intent(in) :: fcast_opts
        type(tree), intent(in) :: watershed_tree
        type(toml_error), allocatable, intent(out) :: error

        type(common_record) :: com
        type(watershed_record) :: bas

        type(keywords) :: kw

        call kw%init_keywords()

        com%kw = kw

        com%name = sim_opts%name
        com%starting_date = sim_opts%starting_date
        com%spinup = sim_opts%spinup_opts
        com%input_fmt = input_fmt
        com%output_opts = output_opts
        com%filenames = filenames
        com%opt = opt_opts
        com%forecast = fcast_opts

        bas%watershed_tree = watershed_tree
        bas%kw = kw

        call dump_bas_and_com(file_toml, com, bas, error)
        if (allocated(error)) return
    end subroutine

    subroutine dump_bas_and_com(file_toml, com, bas, error)
        character(len=*), intent(in) :: file_toml

        type(common_record), intent(inout) :: com
        type(watershed_record), intent(inout) :: bas
        type(toml_error), allocatable, intent(inout) :: error

        integer :: iul

        open(file=trim(file_toml), action='write', newunit=iul)
        call com%dump(iul, error)
        if (allocated(error)) return
        call bas%dump(iul, error)
        if (allocated(error)) return
        close(iul)
    end subroutine
end module