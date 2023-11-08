module mod_snow_reservoir
    use mod_parameter
    use mod_degree_day
    use mod_snow_correction
    use datetime_module

    implicit none

    type :: snow_reservoir
        type(snow_correction) :: correction
        type(degree_day) :: degree_day
        type(parameter) :: max_retention = parameter( &
            value=0, lower=0, upper=0, opti=.false., sameas=0 &
        )
        type(parameter) :: soil_melting = parameter( &
            value=0, lower=0, upper=0, opti=.false., sameas=0 &
        )
        real, allocatable :: svalue(:)
        real :: mvalue 
        real :: h = 0.
        real :: h_max = 0.
        real :: r = 0.
    contains
        procedure :: init => init_snow
        procedure :: production
        procedure :: degree_day_melt
        procedure :: soil_melt
        procedure :: rainfall_melt
        procedure :: evaporation
        procedure :: retention
    end type snow_reservoir

contains

    subroutine init_snow(self, deltat)
        class(snow_reservoir), intent(inout) :: self
        type(timedelta), intent(in) :: deltat(:)

        if (allocated(self%svalue)) deallocate(self%svalue)
        allocate(self%svalue(size(deltat)))

        self%svalue(:) = self%soil_melting%value * deltat(:)%total_seconds() / 86400. / 10.
        self%mvalue = self%max_retention%value * 0.01

        call self%degree_day%init(deltat)
        call self%correction%init()
    end subroutine init_snow

    subroutine production(self, istep, rain, pet, snow, temp, &
            soilmelt, snowmelt, tot_runoff, aet, upet)
        class(snow_reservoir), intent(inout) :: self
        integer, intent(in) :: istep
        real, intent(in) :: rain
        real, intent(in) :: pet
        real, intent(in) :: snow
        real, intent(in) :: temp
        real, intent(out) :: soilmelt
        real, intent(out) :: snowmelt
        real, intent(out) :: tot_runoff
        real, intent(out) :: aet
        real, intent(out) :: upet

        real :: h0
        real :: tempmelt
        real :: rainmelt

        if (self%h == 0) self%r = 0.
        h0 = self%h
        self%h = self%h + snow

        call self%soil_melt(istep, soilmelt)
        call self%degree_day_melt(istep, temp, tempmelt)

        aet = 0
        upet = 0
        if (rain - pet < 0) then
            call self%evaporation(pet - rain, aet, upet)
        else
            call self%rainfall_melt(temp, rain - pet, rainmelt)
        endif

        snowmelt = rainmelt + tempmelt
        call self%retention(h0, rain, pet, snowmelt, tot_runoff)

        if (self%h == 0) self%r = 0.

        if (self%h_max < self%h) then
            self%h_max = self%h
        endif
    end subroutine
    
    subroutine degree_day_melt(self, istep, temp, melt)
        class(snow_reservoir), intent(inout) :: self
        integer, intent(in) :: istep
        real, intent(in) :: temp
        real, intent(out) :: melt

        real :: h0

        melt = 0.
        if (temp > self%degree_day%temperature%value) then
            melt = self%degree_day%cvalue(istep) * &
                (temp - self%degree_day%temperature%value)
            h0 = self%h
            self%h = max(h0 - melt, 0.)
            melt = h0 - self%h 
        endif
    end subroutine

    subroutine soil_melt(self, istep, melt)
        class(snow_reservoir), intent(inout) :: self
        integer, intent(in) :: istep
        real, intent(out) :: melt

        real :: h0

        melt = 0.
        if (self%svalue(istep) > 0) then
            h0 = self%h
            self%h = max(h0 - self%svalue(istep), 0.)
            melt = h0 - self%h
        endif
    end subroutine

    subroutine rainfall_melt(self, temp, rainfall, melt)
        class(snow_reservoir), intent(inout) :: self
        real, intent(in) :: temp
        real, intent(in) :: rainfall
        real, intent(out) :: melt

        real :: h0
        
        if (temp > 0) then
            melt = self%correction%rvalue * rainfall * temp / 79.7
            h0 = self%h
            self%h = max(h0 - melt, 0.)
            melt = h0 - self%h
        endif
    end subroutine

    subroutine retention(self, h0, rain, pet, snowmelt, runoff)
        class(snow_reservoir), intent(inout) :: self
        real, intent(in) :: h0
        real, intent(in) :: rain
        real, intent(in) :: pet
        real, intent(inout) :: snowmelt
        real, intent(out) :: runoff

        real :: eff = 0.
        real :: water
        real :: r0
        real :: retained

        runoff = 0
        if (self%h > 0) then
            water = snowmelt
            if (rain - pet > 0) water = water + (rain - pet)
            r0 = self%r
            self%r = (r0 * h0 + water) / self%h ! Percentage of all liquid water
            self%r = min(self%r, self%mvalue) ! Maximum retention
            retained = min((self%mvalue - self%r) * self%h, water) 
            if (water > 0) then
                eff = 1 - retained / water
                snowmelt = eff * snowmelt
                if (rain - pet > 0) then
                    runoff = eff * (rain - pet)
                endif
                self%h = self%h + retained
            else
                if (rain - pet > 0) runoff = rain - pet
            endif
        endif
    end subroutine

    subroutine evaporation(self, pet, aet, upet)
        class(snow_reservoir), intent(inout) :: self
        real, intent(in) :: pet
        real, intent(out) :: aet
        real, intent(out) :: upet

        real :: h0

        h0 = self%h
        self%h = max(h0 - pet * self%correction%evalue, 0.)
        aet = h0 - self%h
        upet = max(pet - aet, 0.)
    end subroutine
end module 