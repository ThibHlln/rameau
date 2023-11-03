module mod_keywords
    use tomlf
    use serde_error

    implicit none

    character(:), allocatable :: yarea
    character(:), allocatable :: ybaseflow
    character(:), allocatable :: ybaselevel
    character(:), allocatable :: ybasin
    character(:), allocatable :: ybudget
    character(:), allocatable :: ycap
    character(:), allocatable :: ycoefficient
    character(:), allocatable :: yconc
    character(:), allocatable :: ycorrection
    character(:), allocatable :: ycriteria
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
    character(:), allocatable :: yscope
    character(:), allocatable :: yseconds
    character(:), allocatable :: yselected_basins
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
    character(:), allocatable :: ywatertable
    character(:), allocatable :: yweight
    character(:), allocatable :: yweights
    character(:), allocatable :: yzones

contains

    subroutine init_keywords()
        yarea = 'area'
        ybaseflow = 'halflife-baseflow'
        ybaselevel = 'baselevel'
        ybasin = 'basin'
        ybudget = 'budget'
        ycap = 'capacity'
        ycoefficient = 'coefficient'
        yconc = 'concentration'
        ycorrection = 'correction'
        ycriteria = 'criteria'
        ycycles ='cycles'
        ydays = 'days'
        ydegreeday = 'degreeday'
        ydrainage = 'halflife-drainage'
        yemission = 'emission-date'
        yending_date = 'ending-date'
        yexchanges = 'exchanges'
        yfall  = 'halflife-fall'
        yfiles = 'files'
        yfirst = 'first'
        yforecast = 'forecast'
        ygroundwater = 'groundwater'
        ygwobs = 'groundwaterobs'
        ygwpumping = 'groundwaterpumping'
        yhalflife = 'halflife'
        yhours = 'hours'
        yinput_format = 'input-format'
        ylast = 'last'
        yloss = 'loss'
        ymax = 'upper'
        ymaxit = 'maxit'
        ymelting = 'melting'
        ymembers = 'year-members'
        ymeteo = 'meteo'
        ymeteo_files = 'multiple-meteo-files'
        ymin = 'lower'
        yminimum = 'minimum'
        yminutes = 'minutes'
        yname = 'name'
        ynorain = 'norain'
        yobslim = 'obslim'
        yobjective_function = 'river-objective-function'
        yopti = 'opti'
        yoptimization = 'optimization'
        youtput_format = 'outputs'
        yoverflow = 'overflow'
        yparameters = 'parameters'
        ypet = 'pet'
        ypet_decrease = 'pet_decrease'
        yprogressive = 'progressive'
        yprop = 'propagation'
        ypumping = 'pumping'
        ypumping_date = 'pumping_date'
        yquantiles = "quantiles"
        yquantiles_output = "quantiles-output"
        yrainfall = 'rainfall'
        yregression = 'regression'
        yretention = 'retention'
        yrise  = 'halflife-rise'
        yriver = 'river'
        yriverobs = 'riverobs'
        yriverpumping = 'riverpumping'
        yrunsee = 'runsee'
        yscope = 'scope'
        yseconds = 'seconds'
        yselected_basins = 'method'
        ysnow = 'snow'
        yspinup = 'spinup'
        ystarting_date = 'starting-date'
        ystates = 'states'
        ystep = 'step'
        ystorage = 'storage'
        ytemperature = 'temperature'
        ythornthwaite = 'thornthwaite'
        ythreshold = 'threshold'
        ytoml = 'toml'
        ytransfer = 'transfer'
        ytransformation = 'transformation'
        ytree = 'tree'
        ytstep = 'time-step'
        yval = 'value'
        ywatertable = 'watertable'
        yweight = 'weight'
        yweights = 'weights'
        yzones = 'columns'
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