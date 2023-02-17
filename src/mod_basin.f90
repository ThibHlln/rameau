module mod_basin
    use mod_thornthwaite_reservoir
    use mod_edijatno_reservoir
    use mod_parameter
    use mod_delay

    implicit none

    public

    type :: Basin
        character(len=:), allocatable :: name
        integer :: id_basin
        integer :: idownstream
        integer, allocatable :: iupstream(:)

        integer :: strahler_order = 0

        logical :: is_source = .false.
        logical :: is_confluence = .false.

        type(ThornthwaiteReservoir) :: thornthewaite_reservoir
        type(EdijatnoReservoir) :: edijatno_reservoir

        type(parameter) :: area = parameter(value=1, opti=0)
        type(parameter) :: minimum_riverflow = parameter(value=0, opti=0)

        type(parameter) :: time_concentration = parameter( &
            value=0, opti=0, lower=0, upper=45, sameas=0 &
        )
        type(parameter) :: time_propagation = parameter( &
            value=0, opti=0, lower=0, upper=45, sameas=0 &
        )
        type(parameter) :: correction_rainfall = parameter( &
            value=0, opti=0, lower=-50, upper=50, sameas=0 &
        )
        type(parameter) :: correction_pet = parameter( &
            value=0, opti=0, lower=-50, upper=50, sameas=0 &
        )
        type(parameter) :: correction_area = parameter( &
            value=0, opti=0, lower=-50, upper=50, sameas=0 &
        )
        type(DelayFlow) :: concentration = DelayFlow( &
            value=0, opti=0, lower=0, upper=45, sameas=0 &
        )
        type(DelayFlow) :: propagation = DelayFlow( &
            value=0, opti=0, lower=0, upper=45, sameas=0 &
        )

        real, allocatable :: zones(:)
        real, allocatable :: weights(:)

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
