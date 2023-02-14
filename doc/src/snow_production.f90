subroutine snow_production(rain, pet, temp, snow, sw, swe, snow_ret)
    !! Snow melting occur through three physical processes :
    !! 
    !! - with the soil contact
    !! - when reaching a threshold temperature (degree-day model)
    !! - through the energy available in the liquid rainfall

    implicit none

    real, intent(in) :: rain
        !! Rainfall (P) (mm)
    real, intent(in) :: pet
        !! Potential evapotranspiration (mm)
    real, intent(in) :: snow
        !! Snow (mm)
    real, intent(in) :: temp
        !! Temperature (°C)
    real, intent(inout) :: sw
        !! Water conten of the soil (mm)
    real, intent(inout) :: swe
        !! Snow water equivalent (mm)
    real, intent(inout) :: snow_ret
        !! Snow retention (-)

    real :: swhc
        !! Soil water holding capacity (mm)
    real :: snowret_max
        !! Maximum snow retention (-)
    real :: snowmelt_soil
        !! Snow melting on contact with the soil (1/10 mm/day)
    real :: degree_day
        !! Degree-day factor (mm/°C.day)
    real :: snowmelt_temp
        !! Threshold temperature (°C)
    real :: snowevap
        !! Snow evaporation coefficient (%)
    real :: snowmelt_rain
        !! Melting due to rainfall energy (%)

    real :: soil_melt
    real :: temp_melt
    real :: rain_melt
    real :: total_melt
    real :: iswe
    real :: pswe
    real :: psw
    real :: pn
    real :: psnow_ret
    real :: aet
    real :: water
    real :: retained
    real :: eff

    soil_melt = 0.
    temp_melt = 0.
    rain_melt = 0.

    if (swe <= 0.) snow_ret = 0
    iswe = swe
    swe = swe + snow

    if ((swe > 0) .and. (snowmelt_soil > 0)) then
        soil_melt = snowmelt_soil
        pswe = swe
        swe = max(swe - soil_melt, 0)
        soil_melt = pswe - swe
        psw = sw
        sw = min(sw + melt_soil, swhc)
        soil_melt = psw + soil_melt - sw
    endif

    if ((swe > 0) .and. (temp > snowmelt_temp)) then
        temp_melt = degree_day * (temp - snowmelt_temp)
        pswe = swe
        swe = max(swe - temp_melt, 0)
        temp_melt = pswe - swe
    endif

    pn = rain - pet
    if (swe > 1e-4) then
        if (pn < 0) then
            pswe = swe
            swe = max(swe + pn * snowevap, 0)
            aet = pswe = swe
            pn = pn + aet
            pn = min(pn, 0.)
        else
            if ((pn > 0) .and. (temp > 0.)) then
                rain_melt = snowmelt_rain * pn * temp / 79.7
                pswe = swe
                swe = max(swe - rain_melt, 0)
                rain_melt =  pswe - swe
            endif
        endif
        total_melt = temp_melt + rain_melt
        if (swe > 1e-4) then
            water = total_melt
            if (pn > 0.) water = water + pn
            psnow_ret = snow_ret
            snow_ret = (psnow_ret * iswe + water) / swe
            snow_ret = min(snow_ret, snowret_max)
            retained = min((snowret_max - snow_ret) * swe, water)
            if (snow_ret >= 1e-4) then
                eff = 1 - retained / water
                total_melt = total_melt * eff
                if (pn > 0) runoff = pn * eff
                swe = swe + retained
            endif
        endif
        if (stock <= 1e-4) snow_ret = 0.
    else
        swe = 0
    endif
    total_melt = total_melt + soil_melt

end subroutine snow_production






