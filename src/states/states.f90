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
    contains
        procedure :: allocate_gw
    end type

contains

    subroutine allocate_gw(self, nres)
        class(states), intent(inout) :: self
        integer, intent(in) :: nres

        if (allocated(self%h_groundwater)) deallocate(self%h_groundwater)
        allocate(self%h_groundwater(nres))
    end subroutine
end module mod_states