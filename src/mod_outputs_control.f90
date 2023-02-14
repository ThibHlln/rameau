module mod_outputs_control
    use iso_c_binding, only : c_int16_t, c_null_char

    use mod_basin_tree, only : basins
    use mod_simulation

    implicit none
    
    public

    character(len=256), private :: simulation_name

    private :: create_output_directory

contains

    subroutine initialize_outputs_data()

        call runoff%initialize(rainfall, basin_tree)
        call aet%initialize(rainfall, basin_tree)
        call upet%initialize(rainfall, basin_tree)
        call riverflow%initialize(rainfall, basin_tree)
        call riverflow_local%initialize(rainfall, basin_tree)

        call create_output_directory()

    end subroutine initialize_outputs_data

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

        call runoff%write(trim(simulation_name)//"/runoff.csv")
        call riverflow%write(trim(simulation_name)//"/riverflow.csv")
        call riverflow_local%write(trim(simulation_name)//"/riverflow_local.csv")

    end subroutine write_outputs

end module mod_outputs_control