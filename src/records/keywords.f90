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
module mod_keywords
    use tomlf
    use serde_error

    implicit none

    type :: keywords
        character(:), allocatable :: yname
        character(:), allocatable :: yarea
        character(:), allocatable :: ybaseflow
        character(:), allocatable :: ybaselevel
        character(:), allocatable :: ywatershed
        character(:), allocatable :: ybudget
        character(:), allocatable :: ycap
        character(:), allocatable :: ycoefficient
        character(:), allocatable :: yconc
        character(:), allocatable :: ycorrection
        character(:), allocatable :: ymetrics
        character(:), allocatable :: ycycles
        character(:), allocatable :: ydays
        character(:), allocatable :: ydegreeday
        character(:), allocatable :: ydrainage
        character(:), allocatable :: yemission
        character(:), allocatable :: yending_date
        character(:), allocatable :: yexchanges
        character(:), allocatable :: yfall
        character(:), allocatable :: yfiles
        character(:), allocatable :: yfirst
        character(:), allocatable :: yforecast
        character(:), allocatable :: ygroundwater
        character(:), allocatable :: ygwobs
        character(:), allocatable :: ygwpumping
        character(:), allocatable :: yhalflife
        character(:), allocatable :: yhours
        character(:), allocatable :: yinput_format
        character(:), allocatable :: yis_confluence
        character(:), allocatable :: ykalman_date
        character(:), allocatable :: ylast
        character(:), allocatable :: yloss
        character(:), allocatable :: ymax
        character(:), allocatable :: ymaxit
        character(:), allocatable :: ymelting
        character(:), allocatable :: ymembers
        character(:), allocatable :: ymeteo
        character(:), allocatable :: ymeteo_files
        character(:), allocatable :: ymin
        character(:), allocatable :: yminimum
        character(:), allocatable :: yminutes
        character(:), allocatable :: ynorain
        character(:), allocatable :: yobjective_function
        character(:), allocatable :: yobslim
        character(:), allocatable :: yopti
        character(:), allocatable :: yoptimization
        character(:), allocatable :: youtput_format
        character(:), allocatable :: yoverflow
        character(:), allocatable :: yparameters
        character(:), allocatable :: ypet
        character(:), allocatable :: ypet_decrease
        character(:), allocatable :: yprogressive
        character(:), allocatable :: yprop
        character(:), allocatable :: ypumping
        character(:), allocatable :: ypumping_date
        character(:), allocatable :: yquantiles_output
        character(:), allocatable :: yquantiles
        character(:), allocatable :: yrainfall
        character(:), allocatable :: yregression
        character(:), allocatable :: yretention
        character(:), allocatable :: yrise
        character(:), allocatable :: yriver
        character(:), allocatable :: yriverobs
        character(:), allocatable :: yriverpumping
        character(:), allocatable :: yrunsee
        character(:), allocatable :: ysameas
        character(:), allocatable :: yscope
        character(:), allocatable :: yseconds
        character(:), allocatable :: yselected_watersheds
        character(:), allocatable :: ymethod
        character(:), allocatable :: ysnow
        character(:), allocatable :: yspinup
        character(:), allocatable :: ystarting_date
        character(:), allocatable :: ystates
        character(:), allocatable :: ystep
        character(:), allocatable :: ystorage
        character(:), allocatable :: ytemperature
        character(:), allocatable :: ythornthwaite
        character(:), allocatable :: ythreshold
        character(:), allocatable :: ytoml
        character(:), allocatable :: ytransfer
        character(:), allocatable :: ytransformation
        character(:), allocatable :: ytree
        character(:), allocatable :: ytstep
        character(:), allocatable :: yval
        character(:), allocatable :: yvariable
        character(:), allocatable :: yverbose
        character(:), allocatable :: ywatertable
        character(:), allocatable :: yweight
        character(:), allocatable :: yweights
        character(:), allocatable :: yzones
    contains
        procedure :: init_keywords
    end type

contains

    subroutine set_key(ytxt, yin)
        character(len=:), allocatable, intent(inout) :: ytxt
        character(len=*), intent(in) :: yin

        if (.not. allocated(ytxt)) then
            ytxt = yin
        endif
    end subroutine

    subroutine init_keywords(self)
        class(keywords), intent(inout) :: self

        call set_key(self%yarea, 'area')
        call set_key(self%ybaseflow, 'halflife_baseflow')
        call set_key(self%ybaselevel, 'base_level')
        call set_key(self%ywatershed, 'watershed')
        call set_key(self%ybudget, 'budget')
        call set_key(self%ycap, 'capacity')
        call set_key(self%ycoefficient, 'coefficient')
        call set_key(self%yconc, 'concentration_time')
        call set_key(self%ycorrection, 'correction')
        call set_key(self%ymetrics, 'metrics')
        call set_key(self%ycycles,'cycles')
        call set_key(self%ydays, 'days')
        call set_key(self%ydegreeday, 'degree_day')
        call set_key(self%ydrainage, 'halflife_drainage')
        call set_key(self%yemission, 'emission_date')
        call set_key(self%yending_date, 'ending_date')
        call set_key(self%yexchanges, 'exchanges')
        call set_key(self%yfall , 'halflife_fall')
        call set_key(self%yfiles, 'files')
        call set_key(self%yfirst, 'first')
        call set_key(self%yforecast, 'forecast')
        call set_key(self%ygroundwater, 'groundwater')
        call set_key(self%ygwobs, 'groundwaterobs')
        call set_key(self%ygwpumping, 'groundwaterpumping')
        call set_key(self%yhalflife, 'halflife')
        call set_key(self%yhours, 'hours')
        call set_key(self%yinput_format, 'input_format')
        call set_key(self%yis_confluence, 'is_confluence')
        call set_key(self%ykalman_date, 'kalman_date')
        call set_key(self%ylast, 'last')
        call set_key(self%yloss, 'loss')
        call set_key(self%ymax, 'upper')
        call set_key(self%ymaxit, 'maxit')
        call set_key(self%ymelting, 'melting')
        call set_key(self%ymembers, 'year_members')
        call set_key(self%ymeteo, 'meteo')
        call set_key(self%ymeteo_files, 'meteo_files')
        call set_key(self%ymin, 'lower')
        call set_key(self%yminimum, 'minimum_riverflow')
        call set_key(self%yminutes, 'minutes')
        call set_key(self%yname, 'name')
        call set_key(self%ynorain, 'norain')
        call set_key(self%yobslim, 'obslim')
        call set_key(self%yobjective_function, 'river_objective_function')
        call set_key(self%yopti, 'opti')
        call set_key(self%yoptimization, 'optimization')
        call set_key(self%youtput_format, 'outputs')
        call set_key(self%yoverflow, 'overflow')
        call set_key(self%yparameters, 'parameters')
        call set_key(self%ypet, 'pet')
        call set_key(self%ypet_decrease, 'pet_decrease')
        call set_key(self%yprogressive, 'progressive')
        call set_key(self%yprop, 'propagation_time')
        call set_key(self%ypumping, 'pumping')
        call set_key(self%ypumping_date, 'pumping_date')
        call set_key(self%yquantiles, "quantiles")
        call set_key(self%yquantiles_output, "quantiles_output")
        call set_key(self%yrainfall, 'rainfall')
        call set_key(self%yregression, 'regression')
        call set_key(self%yretention, 'retention')
        call set_key(self%yrise , 'halflife_rise')
        call set_key(self%yriver, 'river')
        call set_key(self%yriverobs, 'riverobs')
        call set_key(self%yriverpumping, 'riverpumping')
        call set_key(self%yrunsee, 'runsee')
        call set_key(self%ysameas, 'sameas')
        call set_key(self%yscope, 'scope')
        call set_key(self%yseconds, 'seconds')
        call set_key(self%yselected_watersheds, 'selected_watersheds')
        call set_key(self%ymethod, 'method')
        call set_key(self%ysnow, 'snow')
        call set_key(self%yspinup, 'spinup')
        call set_key(self%ystarting_date, 'starting_date')
        call set_key(self%ystates, 'states')
        call set_key(self%ystep, 'step')
        call set_key(self%ystorage, 'storage')
        call set_key(self%ytemperature, 'temperature')
        call set_key(self%ythornthwaite, 'thornthwaite')
        call set_key(self%ythreshold, 'threshold')
        call set_key(self%ytoml, 'toml')
        call set_key(self%ytransfer, 'transfer')
        call set_key(self%ytransformation, 'transformation')
        call set_key(self%ytree, 'tree')
        call set_key(self%ytstep, 'time_step')
        call set_key(self%yval, 'value')
        call set_key(self%yvariable, 'da_priority')
        call set_key(self%yverbose, 'verbose')
        call set_key(self%ywatertable, 'observed_reservoir')
        call set_key(self%yweight, 'weight')
        call set_key(self%yweights, 'weights')
        call set_key(self%yzones, 'columns')
    end subroutine

    subroutine error_message(key, typ, stat, origin, context, error)
        character(len=*), intent(in) :: key
        character(len=*), intent(in) :: typ
        integer, intent(in) :: stat
        integer, intent(in) :: origin
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error

        character(len=:), allocatable :: msg1
        character(len=:), allocatable :: msg2

        msg1 = "Cannot read "//key
        msg2 = " expected "//typ

        if (stat /= 0) then
            call fatal_error(error, context%report( &
                msg1, origin, msg2))
            return
        end if
    end subroutine

end module