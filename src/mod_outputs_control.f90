module mod_outputs_control
    use iso_c_binding, only : c_int16_t, c_null_char

    use mod_config

    implicit none
    
    public

    character(len=1000), private :: simulation_name

    private :: create_output_directory

contains

    subroutine init_outputs()
        call total_runoff%initialize(rainfall%ntimesteps, basin_tree%nbasin)
        call aet%initialize(rainfall%ntimesteps, basin_tree%nbasin)
        call upet%initialize(rainfall%ntimesteps, basin_tree%nbasin)

        call runoff%initialize(rainfall%ntimesteps, basin_tree%nbasin)
        call seepage%initialize(rainfall%ntimesteps, basin_tree%nbasin)

        call riverflow%initialize(rainfall%ntimesteps, basin_tree%nbasin)
        call riverflow_local%initialize(rainfall%ntimesteps, basin_tree%nbasin)

        call create_output_directory()
    end subroutine init_outputs

    subroutine create_output_directory()
        integer :: i

        interface
            function mkdir(path, mode) bind(c, name="mkdir")
                use iso_c_binding
                integer(c_int) :: mkdir
                character(kind=c_char, len=1) :: path(*)
                integer(c_int16_t), value :: mode
            end function mkdir
        end interface

        write(simulation_name, '("outputs-", A)') trim(name)

        i = mkdir(trim(adjustl(simulation_name))//C_NULL_CHAR, int(o'770', c_int16_t))
    end subroutine create_output_directory

    subroutine write_outputs()
        call total_runoff%write(trim(simulation_name)//"/total_runoff.csv", basin_tree%basins)
        call runoff%write(trim(simulation_name)//"/runoff.csv", basin_tree%basins)
        call seepage%write(trim(simulation_name)//"/seepage.csv", basin_tree%basins)
        call riverflow%write(trim(simulation_name)//"/riverflow.csv", basin_tree%basins)
        call riverflow_local%write(trim(simulation_name)//"/riverflow_local.csv", basin_tree%basins)
    end subroutine write_outputs

end module mod_outputs_control