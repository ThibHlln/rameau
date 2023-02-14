subroutine production(rain, pet, runoff, aet, deficit, sw)
    !! Production function using the Thornthwaite equation (Thornthwaite, 1948)
    !! 
    !! If \( PET <= P \) then
    !! \begin{align*}
    !!   AET & = PET \\
    !!   SW & = SW + (P - PET)
    !! \end{align*}
    !! If \( SW > SWHC \) then
    !! \begin{align*}
    !!   R & = SW - SWHC \\
    !!   SW & = SWHC
    !! \end{align*}
    !! else $$R = 0$$
    !!
    !! If \( PET > P \) then
    !! \begin{align*}
    !!   SW & = \max(0, SW - (PET - P)) \\
    !!   AET &= P + SW \\
    !!   D &= max(0, PET-AET)
    !! \end{align*}

    implicit none

    real, intent(in) :: rain
        !! Rainfall (P) (mm)
    real, intent(in) :: pet
        !! Potential evapotranspiration (mm)
    real, intent(out) :: runoff
        !! Total runoff (R) (mm)
    real, intent(out) :: aet
        !! Actual evapotranspiration (mm)
    real, intent(out) :: deficit
        !! Water deficienty / Unsatisfied potential evapotranspiration (D) (mm)
    real, intent(inout) :: sw
        !! Water conten of the soil (mm)

    real :: swhc
        !! Soil water holding capacity (mm)

    if (pet <= rain) then
        aet = rain
        sw = sw + (rain - pet)
        if (sw > swhc) then
            runoff = sw - swhc
            sw = swhc
        else
            runoff = 0
        endif
    else
        sw = max(0, sw - (pet - rain))
        aet = rain + sw
        deficit = max(0, pet - aet)
    endif

end subroutine production