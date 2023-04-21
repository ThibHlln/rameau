module mod_outputs_control
    use iso_c_binding, only : c_int16_t, c_null_char

    use mod_output
    use mod_tree

    implicit none
    
    public

    type(output) :: total_runoff
    type(output) :: aet
    type(output) :: upet

    type(output) :: runoff
    type(output) :: seepage
    type(output) :: runoff_overflow

    type(output) :: riverflow
    type(output) :: riverflow_local

    type(output), allocatable :: baseflow(:)
    type(output), allocatable :: drainage(:)
    type(output), allocatable :: exchanges_flow(:)
    type(output), allocatable :: gw_overflow(:)
    type(output), allocatable :: gw_state(:)

    type(output) :: watertable

    type :: output_control
        character(len=1000) :: simulation_name
    contains
        procedure :: init => init_outputs
        procedure, private :: create_output_directory
        procedure :: write_outputs
    end type output_control

contains

    subroutine init_outputs(self, name, ntimesteps, basin_tree)
        class(output_control), intent(inout) :: self
        character(len=*), intent(in) :: name
        integer, intent(in) :: ntimesteps
        type(tree), intent(in) :: basin_tree

        integer :: nbasin
        integer :: i
        integer :: m

        nbasin = basin_tree%nbasin

        write(self%simulation_name, '("outputs-", A)') trim(name)

        call total_runoff%initialize(ntimesteps, nbasin)
        call aet%initialize(ntimesteps, nbasin)
        call upet%initialize(ntimesteps, nbasin)

        call runoff%initialize(ntimesteps,nbasin)
        call seepage%initialize(ntimesteps, nbasin)
        call runoff_overflow%initialize(ntimesteps, nbasin)

        call riverflow%initialize(ntimesteps, nbasin)
        call riverflow_local%initialize(ntimesteps, nbasin)

        call watertable%initialize(ntimesteps, nbasin)
        watertable%nodata = 9999.

        if (allocated(gw_state)) deallocate(gw_state)
        if (allocated(baseflow)) deallocate(baseflow)
        if (allocated(exchanges_flow)) deallocate(exchanges_flow)
        if (allocated(drainage)) deallocate(drainage)
        if (allocated(gw_overflow)) deallocate(gw_overflow)
        allocate(gw_state(basin_tree%ngw_reservoir))
        allocate(baseflow(basin_tree%ngw_reservoir))
        allocate(exchanges_flow(basin_tree%ngw_reservoir))
        allocate(drainage(basin_tree%ngw_reservoir))
        allocate(gw_overflow(basin_tree%ngw_reservoir))
        do i = 1, basin_tree%ngw_reservoir
            call gw_state(i)%initialize(ntimesteps, nbasin)
            call baseflow(i)%initialize(ntimesteps, nbasin)
            call exchanges_flow(i)%initialize(ntimesteps, nbasin)
            call drainage(i)%initialize(ntimesteps, nbasin)
            call gw_overflow(i)%initialize(ntimesteps, nbasin)
        enddo

    end subroutine init_outputs

    subroutine create_output_directory(self)
        class(output_control), intent(inout) :: self
        integer :: i

        interface
            function mkdir(path, mode) bind(c, name="mkdir")
                use iso_c_binding
                integer(c_int) :: mkdir
                character(kind=c_char, len=1) :: path(*)
                integer(c_int16_t), value :: mode
            end function mkdir
        end interface

        i = mkdir(trim(adjustl(self%simulation_name))//C_NULL_CHAR, int(o'770', c_int16_t))
    end subroutine create_output_directory

    subroutine write_outputs(self, basin_tree)
        class(output_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree

        character(len=100):: label
        integer :: i

        call self%create_output_directory()

        call total_runoff%write(trim(self%simulation_name)//"/total_runoff.csv", basin_tree%basins)
        call runoff%write(trim(self%simulation_name)//"/runoff.csv", basin_tree%basins)
        call seepage%write(trim(self%simulation_name)//"/seepage.csv", basin_tree%basins)
        call runoff_overflow%write(trim(self%simulation_name)//"/runoff_overflow.csv", basin_tree%basins)
        call riverflow%write(trim(self%simulation_name)//"/riverflow.csv", basin_tree%basins)
        call riverflow_local%write(trim(self%simulation_name)//"/riverflow_local.csv", basin_tree%basins)

        do i = 1, basin_tree%ngw_reservoir
            write(label, "(A, I0, A)") trim(self%simulation_name)//"/baseflow_", i, ".csv"
            call baseflow(i)%write(trim(label), basin_tree%basins)
            write(label, "(A, I0, A)") trim(self%simulation_name)//"/exchanges_flow_", i, ".csv"
            call exchanges_flow(i)%write(trim(label), basin_tree%basins)
            write(label, "(A, I0, A)") trim(self%simulation_name)//"/drainage_", i, ".csv"
            call drainage(i)%write(trim(label), basin_tree%basins)
            write(label, "(A, I0, A)") trim(self%simulation_name)//"/groundwater_overflow_", i, ".csv"
            call gw_overflow(i)%write(trim(label), basin_tree%basins)
        enddo

        call watertable%write(trim(self%simulation_name)//"/watertable.csv", basin_tree%basins)
    end subroutine write_outputs

end module mod_outputs_control