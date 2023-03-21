module mod_groundwater_reservoir
    use mod_parameter
    use mod_halflife
    use mod_storage

    implicit none

    type :: groundwater_reservoir
        type(parameter) :: base_level = parameter( &
            value=0, opti=0, sameas=0, min=0, max=50 &
        )
        type(halflife) :: halflife = halflife( &
            time=parameter( &
                value=0, opti=0, sameas=0, min=0, max=50 &
            ) &
        )
        type(parameter) :: exchanges = parameter( &
            value=0, opti=0, sameas=0, min=0, max=50 &
        )
        type(storage) :: storage 
        real :: h = 0.
        real :: weight = 0.
    contains
        procedure :: transfer
    end type groundwater_reservoir

contains

    subroutine transfer(self, istep, seepage, baseflow, exchange_flow, gw_state)
        class(groundwater_reservoir), intent(inout) :: self
        integer, intent(in) :: istep
        real, intent(in) :: seepage
        real, intent(out) :: baseflow
        real, intent(out) :: exchange_flow
        real, intent(out) :: gw_state

        real :: h0

        h0 = self%h + seepage

        baseflow = min(h0 / self%halflife%value(istep), h0)
        self%h = h0 - baseflow

        exchange_flow = 0.
        if (self%exchanges%value /= 0.) then
            exchange_flow = max(self%exchanges%value / 100. * baseflow, -baseflow)
            baseflow = max(baseflow + exchange_flow, 0.)
        endif

        gw_state = self%h

    end subroutine transfer
end module mod_groundwater_reservoir