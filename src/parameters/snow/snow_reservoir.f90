! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
module mod_snow_reservoir
    use mod_parameter
    use mod_degree_day
    use mod_snow_correction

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
        real :: svalue
        real :: mvalue 
        real :: h = 0.
        real :: t_min
        real :: h_max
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
        integer, intent(in) :: deltat

        self%t_min = 1e+20 ! Only used for optimization
        self%h_max = 0.0 ! Onlye used for optimization
        self%svalue = self%soil_melting%value * deltat / 86400. / 10.
        self%mvalue = self%max_retention%value * 0.01

        call self%degree_day%init(deltat)
        call self%correction%init()
    end subroutine init_snow

    subroutine production(self, rain, pet, snow, temp, &
            soilmelt, snowmelt, tot_runoff, aet, upet)
        class(snow_reservoir), intent(inout) :: self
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
        real :: ctemp, csnow, crain

        ctemp = temp + self%correction%temperature%value
        csnow = snow
        crain = rain

        if (csnow == 1e+20) then
            if (ctemp < 0.0) then
                csnow = rain
                crain = 0.0
            else
                csnow = 0.0
            endif
        endif
        
        if (ctemp < self%t_min) then
            self%t_min = ctemp
        endif

        if (self%h == 0) self%r = 0.
        h0 = self%h
        self%h = h0 + csnow

        tempmelt = 0.
        rainmelt = 0.

        call self%soil_melt(soilmelt)
        call self%degree_day_melt(ctemp, tempmelt)

        aet = 0
        upet = 0
        if (crain < pet) then
            call self%evaporation(pet - crain, aet, upet)
        else
            call self%rainfall_melt(ctemp, crain - pet, rainmelt)
            upet = pet
        endif

        snowmelt = rainmelt + tempmelt
        call self%retention(h0, crain, pet, snowmelt, tot_runoff)

        if (self%h == 0) self%r = 0.

        if (self%h_max < self%h) then
            self%h_max = self%h
        endif
    end subroutine
    
    subroutine degree_day_melt(self, temp, melt)
        class(snow_reservoir), intent(inout) :: self
        real, intent(in) :: temp
        real, intent(out) :: melt

        real :: h0

        melt = 0.
        if (temp > self%degree_day%temperature%value) then
            melt = self%degree_day%cvalue * &
                (temp - self%degree_day%temperature%value)
            h0 = self%h
            self%h = max(h0 - melt, 0.)
            melt = h0 - self%h 
        endif
    end subroutine

    subroutine soil_melt(self, melt)
        class(snow_reservoir), intent(inout) :: self
        real, intent(out) :: melt

        real :: h0

        melt = 0.
        if (self%svalue > 0) then
            h0 = self%h
            self%h = max(h0 - self%svalue, 0.)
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
        real :: retained

        runoff = 0
        if (self%h > 0) then
            water = snowmelt + max(rain - pet, 0.)
            self%r = (self%r * h0 + water) / self%h ! Percentage of all liquid water
            self%r = min(self%r, self%mvalue) ! Maximum retention
            retained = min((self%mvalue - self%r) * self%h, water) 
            if (water > 0) then
                eff = 1 - retained / water
                snowmelt = eff * snowmelt
                runoff = max(eff * (rain - pet), 0.)
                self%h = self%h + retained
            else
                runoff = max(rain - pet, 0.)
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
        upet = max(pet * self%correction%evalue - aet, 0.)
    end subroutine
end module 