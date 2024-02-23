module mod_keywords
    use tomlf
    use serde_error

    implicit none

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
    character(:), allocatable :: yname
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

    subroutine set_key(ytxt, yin)
        character(len=:), allocatable, intent(inout) :: ytxt
        character(len=*), intent(in) :: yin

        if (.not. allocated(ytxt)) then
            ytxt = yin
        endif
    end subroutine

    subroutine init_keywords()
        call set_key(yarea, 'area')
        call set_key(ybaseflow, 'halflife_baseflow')
        call set_key(ybaselevel, 'base_level')
        call set_key(ywatershed, 'watershed')
        call set_key(ybudget, 'budget')
        call set_key(ycap, 'capacity')
        call set_key(ycoefficient, 'coefficient')
        call set_key(yconc, 'concentration_time')
        call set_key(ycorrection, 'correction')
        call set_key(ymetrics, 'metrics')
        call set_key(ycycles,'cycles')
        call set_key(ydays, 'days')
        call set_key(ydegreeday, 'degree_day')
        call set_key(ydrainage, 'halflife_drainage')
        call set_key(yemission, 'emission_date')
        call set_key(yending_date, 'ending_date')
        call set_key(yexchanges, 'exchanges')
        call set_key(yfall , 'halflife_fall')
        call set_key(yfiles, 'files')
        call set_key(yfirst, 'first')
        call set_key(yforecast, 'forecast')
        call set_key(ygroundwater, 'groundwater')
        call set_key(ygwobs, 'groundwaterobs')
        call set_key(ygwpumping, 'groundwaterpumping')
        call set_key(yhalflife, 'halflife')
        call set_key(yhours, 'hours')
        call set_key(yinput_format, 'input_format')
        call set_key(yis_confluence, 'is_confluence')
        call set_key(ykalman_date, 'kalman_date')
        call set_key(ylast, 'last')
        call set_key(yloss, 'loss')
        call set_key(ymax, 'upper')
        call set_key(ymaxit, 'maxit')
        call set_key(ymelting, 'melting')
        call set_key(ymembers, 'year_members')
        call set_key(ymeteo, 'meteo')
        call set_key(ymeteo_files, 'meteo_files')
        call set_key(ymin, 'lower')
        call set_key(yminimum, 'minimum_riverflow')
        call set_key(yminutes, 'minutes')
        call set_key(yname, 'name')
        call set_key(ynorain, 'norain')
        call set_key(yobslim, 'obslim')
        call set_key(yobjective_function, 'river_objective_function')
        call set_key(yopti, 'opti')
        call set_key(yoptimization, 'optimization')
        call set_key(youtput_format, 'outputs')
        call set_key(yoverflow, 'overflow')
        call set_key(yparameters, 'parameters')
        call set_key(ypet, 'pet')
        call set_key(ypet_decrease, 'pet_decrease')
        call set_key(yprogressive, 'progressive')
        call set_key(yprop, 'propagation_time')
        call set_key(ypumping, 'pumping')
        call set_key(ypumping_date, 'pumping_date')
        call set_key(yquantiles, "quantiles")
        call set_key(yquantiles_output, "quantiles_output")
        call set_key(yrainfall, 'rainfall')
        call set_key(yregression, 'regression')
        call set_key(yretention, 'retention')
        call set_key(yrise , 'halflife_rise')
        call set_key(yriver, 'river')
        call set_key(yriverobs, 'riverobs')
        call set_key(yriverpumping, 'riverpumping')
        call set_key(yrunsee, 'runsee')
        call set_key(ysameas, 'sameas')
        call set_key(yscope, 'scope')
        call set_key(yseconds, 'seconds')
        call set_key(yselected_watersheds, 'selected_watersheds')
        call set_key(ymethod, 'method')
        call set_key(ysnow, 'snow')
        call set_key(yspinup, 'spinup')
        call set_key(ystarting_date, 'starting_date')
        call set_key(ystates, 'states')
        call set_key(ystep, 'step')
        call set_key(ystorage, 'storage')
        call set_key(ytemperature, 'temperature')
        call set_key(ythornthwaite, 'thornthwaite')
        call set_key(ythreshold, 'threshold')
        call set_key(ytoml, 'toml')
        call set_key(ytransfer, 'transfer')
        call set_key(ytransformation, 'transformation')
        call set_key(ytree, 'tree')
        call set_key(ytstep, 'time_step')
        call set_key(yval, 'value')
        call set_key(yvariable, 'da_priority')
        call set_key(yverbose, 'verbose')
        call set_key(ywatertable, 'observed_reservoir')
        call set_key(yweight, 'weight')
        call set_key(yweights, 'weights')
        call set_key(yzones, 'columns')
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