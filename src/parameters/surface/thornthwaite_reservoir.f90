module mod_thornthwaite_reservoir
    !! Production function using the Thornthwaite equation (Thornthwaite, 1948)
    use mod_parameter
    implicit none
    private

    public :: thornthwaite_reservoir, production_thornthwaite

    type :: thornthwaite_reservoir
        type(parameter) :: capacity = parameter(&
            value=0, lower=0, upper=500., opti=.false., sameas=0)
            !! Soil water holding capacity (mm)
        real :: sw = 0
            !! Water content of the soil (mm)
        real :: sw_max = 0.0
    contains
        procedure :: production => production_thornthwaite
    end type thornthwaite_reservoir

    contains

    subroutine production_thornthwaite(self, rain, pet, runoff, aet, upet)
        class(thornthwaite_reservoir), intent(inout) :: self
        real, intent(in) :: rain
            !! Rainfall (P) (mm)
        real, intent(in) :: pet
            !! Potential evapotranspiration (mm)
        real, intent(out) :: runoff
            !! Total runoff (R) (mm)
        real, intent(out) :: aet
            !! Actual evapotranspiration (mm)
        real, intent(out) :: upet
            !! Water deficienty / Unsatisfied potential evapotranspiration (D) (mm)

        upet = 0.

        if (pet <= rain) then
            aet = pet
            self%sw = self%sw + (rain - pet)
            if (self%sw > self%capacity%value) then
                runoff = self%sw - self%capacity%value
                self%sw = self%capacity%value
            else
                runoff = 0
            endif
        else
            aet = min(rain + self%sw, pet)
            self%sw = max(0., self%sw - (pet - rain))
            upet = max(0., pet - aet)
            runoff = 0
        endif

        if (self%sw_max < self%sw) then
            self%sw_max = self%sw
        endif

    end subroutine production_thornthwaite

end module mod_thornthwaite_reservoir