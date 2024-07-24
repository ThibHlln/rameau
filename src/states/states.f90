module mod_states
    implicit none

    type :: states
        real :: h_thornthwaite
        real :: h_edijatno
        real :: h_transfer
        real :: h_snow
        real :: r_snow
        real, allocatable :: h_groundwater(:)
        real :: h_pump_riv
        real :: h_pump_gw
        real :: gm_pump_riv
        real :: gm_pump_gw
        real, allocatable :: q_local(:)
        real, allocatable :: q_outlet(:)
    contains
        procedure :: allocate
    end type

contains

    subroutine allocate(self, nres, nloc, nout)
        class(states), intent(inout) :: self
        integer, intent(in) :: nres
        integer, intent(in) :: nloc
        integer, intent(in) :: nout

        if (allocated(self%h_groundwater)) deallocate(self%h_groundwater)
        allocate(self%h_groundwater(nres))
        self%h_groundwater = 0.0

        if (allocated(self%q_local)) deallocate(self%q_local)
        allocate(self%q_local(nloc))
        self%q_local = 0.0

        if (allocated(self%q_outlet)) deallocate(self%q_outlet)
        allocate(self%q_outlet(nout))
        self%q_outlet = 0.0
    end subroutine
end module mod_states