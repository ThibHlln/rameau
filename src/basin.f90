module mod_basin
    use mod_correction
    use mod_pumping
    use mod_thornthwaite_reservoir
    use mod_edijatno_reservoir
    use mod_transfer_reservoir
    use mod_groundwater_reservoir

    use mod_parameter
    use mod_delay_flow

    use mod_meteo

    implicit none

    public

    type :: basin
        character(len=:), allocatable :: name
        integer :: id_basin
        integer :: ibasin
        integer :: idownstream
        integer, allocatable :: iupstream(:)

        integer :: strahler_order = 0

        logical :: is_source = .false.
        logical :: is_confluence = .false.

        type(parameter) :: area = parameter(value=1, opti=0)
        type(parameter) :: minimum_riverflow = parameter(value=0, opti=0)

        type(delay_flow) :: concentration = delay_flow( &
            time = parameter( &
                value=0, opti=0, min=0, max=45, sameas=0 &
            ) &
        )
        type(delay_flow) :: propagation = delay_flow( &
            time = parameter( &
                value=0, opti=0, min=0, max=45, sameas=0 &
            ) &
        )
        
        type(correction) :: correction
        type(thornthewaite_reservoir) :: thornthewaite
        type(edijatno_reservoir) :: edijatno
        type(transfer_reservoir) :: transfer
        type(groundwater_reservoir) :: gw
        type(pumping) :: pumping
        
        type(meteo) :: meteo

        real :: area_cum

        !procedure :: add_thornthewaite_reservoir
    end type

!    subroutine add_thornthewaite_reservoir(self, reservoir)
!        class(Basin), intent(inout) :: self
!        type(ThornthwaiteReservoir), intent(in) :: reservoir
!
!        type(ThornthwaiteReservoir), allocatable :: tmp_res(:)
!        integer :: nres
!
!        if (allocated(self%thornthewaite_reservoir)) then
!            nres = size(self%thornthewaite_reservoir)
!            allocate(tmp_res(nres + 1))
!            tmp_res(:nres) = self%thornthewaite_reservoir
!            deallocate(self%thornthewaite_reservoir)
!        else
!            nres = 0
!            allocate(tmp_res(nres + 1))
!        endif
!
!        tmp_res(nres + 1) = reservoir
!
!        allocate(self%thornthewaite_reservoir(nres + 1))
!        self%thornthewaite_reservoir = tmp_res
!        deallocate(tmp_res)
!        
!    end subroutine add_thornthewaite_reservoir
!
end module mod_basin
