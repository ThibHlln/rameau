module mod_edijatno_reservoir
    !! Production function using the GR3J equation
    use mod_parameter
    implicit none
    private
    
    public :: edijatno_reservoir, production_edijatno

    type :: edijatno_reservoir
        type(parameter) :: capacity = parameter(&
            value=150., lower=0, upper=650, opti=.false., sameas=0)
            !! Soil water holding capacity (mm)
        logical :: pet_decrease = .false.
            !! Toggle PET decreasing when the soil water content is lower than 50 %
        real :: sw = 0.0
            !! Water content of the soil (mm)
        real :: sw_max = 0.0
    contains
        procedure :: production => production_edijatno
    end type edijatno_reservoir

    contains

    subroutine production_edijatno(self, rain, pet, runoff, aet, upet)
        class(edijatno_reservoir), intent(inout) :: self
        
        real, intent(in) :: rain
        real, intent(in) :: pet
        real, intent(out) :: runoff
        real, intent(out) :: aet
        real, intent(out) :: upet

        real :: rainr
        real :: petr
        real :: psw
        real :: overflow
        real :: swhc_lim

        runoff = 0.
        aet = 0.
        upet = 0.
        rainr = rain - pet
        rainr = max(rainr, 0.)
        petr = pet - rain
        petr = max(petr, 0.)
        if (abs(rain - pet) < 1e-6) then
            aet = pet
        else if (petr > 0) then
            psw = self%sw
            if (.not. self%pet_decrease) then
                self%sw = psw * (1. - tanh(petr/self%capacity%value)) &
                        / (1. + (1. - self%sw/self%capacity%value) * tanh(petr/self%capacity%value))
            else
                swhc_lim = 0.5 * self%capacity%value
                if (psw > swhc_lim) then
                    ! No limitations and nominal PET
                    self%sw = psw - petr
                else
                    ! Identical law applied with swhc_lim
                    self%sw = psw * (1. - tanh(petr/swhc_lim)) &
                             / (1. + (1. - psw/swhc_lim) * tanh(petr/swhc_lim))
                end if
            end if
            self%sw = max(0., self%sw)
            aet = rainr + psw - self%sw
            upet = pet - aet
        else if (rainr > 0.) then
            aet = pet
            psw = self%sw
            self%sw = (psw + self%capacity%value * tanh(rainr / self%capacity%value))  &
                / (1 + psw / self%capacity%value * tanh(rainr / self%capacity%value))
            overflow  = max(self%sw - self%capacity%value , 0.)
            ! Following test actually useless
            ! since even if  rainr = +inifity, sw = swhc
            self%sw = min(self%sw , self%capacity%value)
            runoff = rainr - (self%sw - psw) + overflow
        endif
    
        if (self%sw_max < self%sw) then
            self%sw_max = self%sw
        endif
    end subroutine production_edijatno

end module mod_edijatno_reservoir