module mod_keywords
    use tomlf
    use serde_error

    implicit none

    character(:), allocatable :: ybasin
    character(:), allocatable :: yriver
    character(:), allocatable :: ymeteo
    character(:), allocatable :: ythornthwaite
    character(:), allocatable :: yprogressive
    character(:), allocatable :: ytransfer
    character(:), allocatable :: ycorrection
    character(:), allocatable :: ypumping
    character(:), allocatable :: ygroundwater
    character(:), allocatable :: ysnow
    character(:), allocatable :: ymelting
    character(:), allocatable :: yretention
    character(:), allocatable :: ydegreeday
    character(:), allocatable :: ytemperature
    character(:), allocatable :: ypet
    character(:), allocatable :: yrainfall
    character(:), allocatable :: ycoefficient
    character(:), allocatable :: yweight
    character(:), allocatable :: yarea
    character(:), allocatable :: yminimum
    character(:), allocatable :: yconc
    character(:), allocatable :: yprop
    character(:), allocatable :: ywatertable
    character(:), allocatable :: ystorage
    character(:), allocatable :: ybaselevel
    character(:), allocatable :: ybaseflow
    character(:), allocatable :: ydrainage
    character(:), allocatable :: yexchanges
    character(:), allocatable :: yoverflow
    character(:), allocatable :: yregression
    character(:), allocatable :: yzones
    character(:), allocatable :: yweights
    character(:), allocatable :: yrise
    character(:), allocatable :: yfall
    character(:), allocatable :: ycap
    character(:), allocatable :: ypet_decrease
    character(:), allocatable :: yrunsee
    character(:), allocatable :: yhalflife
    character(:), allocatable :: ythreshold
    character(:), allocatable :: yloss
    character(:), allocatable :: ymin
    character(:), allocatable :: ymax
    character(:), allocatable :: yopti
    character(:), allocatable :: yval
    character(:), allocatable :: yname
    character(:), allocatable :: yinput_format
    character(:), allocatable :: youtput_format
    character(:), allocatable :: yforecast
    character(:), allocatable :: yoptimization
    character(:), allocatable :: yfiles
    character(:), allocatable :: ydays
    character(:), allocatable :: yhours
    character(:), allocatable :: yminutes
    character(:), allocatable :: yseconds
    character(:), allocatable :: yemission
    character(:), allocatable :: yscope
    character(:), allocatable :: ymembers
    character(:), allocatable :: ymeteo_files
    character(:), allocatable :: ystarting_date
    character(:), allocatable :: ytstep
    character(:), allocatable :: ybudget
    character(:), allocatable :: ycriteria
    character(:), allocatable :: yparameters
    character(:), allocatable :: ytoml
    character(:), allocatable :: ytree
    character(:), allocatable :: ygwpumping
    character(:), allocatable :: ygwobs
    character(:), allocatable :: yriverpumping
    character(:), allocatable :: yriverobs
    character(:), allocatable :: ymaxit
    character(:), allocatable :: ycycles
    character(:), allocatable :: yending_date
    character(:), allocatable :: ytransformation
    character(:), allocatable :: yselected_basins
    character(:), allocatable :: yobjective_function
    character(:), allocatable :: yfirst
    character(:), allocatable :: ylast
    character(:), allocatable :: ystep

contains

    subroutine init_keywords()
        ypet_decrease = 'pet_decrease'
        yfirst = 'first'
        ylast = 'last'
        ystep = 'step'
        ymaxit = 'maxit'
        ycycles ='cycles'
        yending_date = 'ending-date'
        ytransformation = 'transformation'
        yselected_basins = 'method'
        yobjective_function = 'river-objective-function'
        ygwpumping = 'groundwaterpumping'
        ygwobs = 'groundwaterobs'
        yriverpumping = 'riverpumping'
        yriverobs = 'riverobs'
        ytree = 'tree'
        ytoml = 'toml'
        yparameters = 'parameters'
        ybudget = 'budget'
        ycriteria = 'criteria'
        ytstep = 'time-step'
        ystarting_date = 'starting-date'
        ymeteo_files = 'multiple-meteo-files'
        ydays = 'days'
        yseconds = 'seconds'
        yminutes = 'minutes'
        yhours = 'hours'
        yname = 'name'
        yforecast = 'forecast'
        yoptimization = 'optimization'
        yemission = 'emission-date'
        yscope = 'scope'
        ymembers = 'year-members'
        yfiles = 'files'
        yinput_format = 'input-format'
        youtput_format = 'outputs'
        ybasin = 'basin'
        yriver = 'river'
        ymeteo = 'meteo'
        ythornthwaite = 'thornthwaite'
        yprogressive = 'progressive'
        ytransfer = 'transfer'
        ycorrection = 'correction'
        ypumping = 'pumping'
        ygroundwater = 'groundwater'
        ysnow = 'snow'
        ymelting = 'melting'
        yretention = 'retention'
        ydegreeday = 'degreeday'
        ytemperature = 'temperature'
        ypet = 'pet'
        yrainfall = 'rainfall'
        ycoefficient = 'coefficient'
        yweight = 'weight'
        yarea = 'area'
        yminimum = 'minimum'
        yconc = 'concentration'
        yprop = 'propagation'
        ywatertable = 'watertable'
        ystorage = 'storage'
        ybaselevel = 'baselevel'
        ybaseflow = 'halflife-baseflow'
        ydrainage = 'halflife-drainage'
        yexchanges = 'exchanges'
        yoverflow = 'overflow'
        yregression = 'regression'
        yzones = 'columns'
        yweights = 'weights'
        yrise  = 'halflife-rise'
        yfall  = 'halflife-fall'
        ycap = 'capacity'
        yrunsee = 'runsee'
        yhalflife = 'halflife'
        ythreshold = 'threshold'
        yloss = 'loss'
        yval = 'value'
        yopti = 'opti'
        ymin = 'lower'
        ymax = 'upper'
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