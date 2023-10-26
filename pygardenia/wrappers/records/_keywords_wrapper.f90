module wrapper_keywords
    use mod_keywords
    use iso_c_binding
    use mod_utils_strings

    character(kind=c_char) :: ylabels2(79 * 101)

contains

    subroutine iterate(ystr, k)
        character(len=*), intent(in) :: ystr
        integer, intent(inout) :: k


        call copy_string_ftoc(ystr, ylabels2(k:(k-1) + len_trim(ystr)))
        k = k + 101
    end subroutine

    subroutine keywords_init_keywords(ylabels) bind (c)
        character(kind=c_char), intent(out) :: ylabels(79 * 101)
        integer :: k

        call init_keywords()

        k = 1
        call iterate(ybasin, k) ! 0
        call iterate(yriver, k) ! 1
        call iterate(ymeteo, k) ! 2
        call iterate(ythornthwaite, k) ! 3
        call iterate(yprogressive, k) ! 4
        call iterate(ytransfer, k) ! 5
        call iterate(ycorrection, k) ! 6
        call iterate(ypumping, k) ! 7
        call iterate(ygroundwater, k) ! 8
        call iterate(ysnow, k) ! 9
        call iterate(ymelting, k) ! 10
        call iterate(yretention, k)! 11
        call iterate(ydegreeday, k)! 12
        call iterate(ytemperature, k)! 13
        call iterate(ypet, k)! 14
        call iterate(yrainfall, k)! 15
        call iterate(ycoefficient, k)! 16
        call iterate(yweight, k)! 17
        call iterate(yarea, k)! 18
        call iterate(yminimum, k)! 19
        call iterate(yconc, k)! 20
        call iterate(yprop, k)! 21
        call iterate(ywatertable, k)! 22
        call iterate(ystorage, k)! 23
        call iterate(ybaselevel, k)! 24
        call iterate(ybaseflow, k)! 25
        call iterate(ydrainage, k)! 26
        call iterate(yexchanges, k)! 27
        call iterate(yoverflow, k)! 28
        call iterate(yregression, k)! 29
        call iterate(yzones, k)! 30
        call iterate(yweights, k)! 31
        call iterate(yrise, k)! 32
        call iterate(yfall, k)! 33
        call iterate(ycap, k)! 34
        call iterate(ypet_decrease, k)! 35
        call iterate(yrunsee, k)! 36
        call iterate(yhalflife, k)! 37
        call iterate(ythreshold, k)! 38
        call iterate(yloss, k)! 39
        call iterate(ymin, k)! 40
        call iterate(ymax, k)! 41
        call iterate(yopti, k)! 42
        call iterate(yval, k)! 43
        call iterate(yname, k)! 44
        call iterate(yinput_format, k)! 45
        call iterate(youtput_format, k)! 46
        call iterate(yforecast, k)! 47
        call iterate(yoptimization, k)! 48
        call iterate(yfiles, k)! 49
        call iterate(ydays, k)! 50
        call iterate(yhours, k)! 51
        call iterate(yminutes, k)! 52
        call iterate(yseconds, k)! 53
        call iterate(yemission, k)! 54
        call iterate(yscope, k)! 55
        call iterate(ymembers, k)! 56
        call iterate(ymeteo_files, k)! 57
        call iterate(ystarting_date, k)! 58
        call iterate(ytstep, k)! 59
        call iterate(ybudget, k)! 60
        call iterate(ycriteria, k)! 61
        call iterate(yparameters, k)! 62
        call iterate(ytoml, k)! 63
        call iterate(ytree, k)! 64
        call iterate(ygwpumping, k)! 65
        call iterate(ygwobs, k)! 66
        call iterate(yriverpumping, k)! 67
        call iterate(yriverobs, k)! 68
        call iterate(ymaxit, k)! 69
        call iterate(ycycles, k)! 70
        call iterate(yending_date, k)! 71
        call iterate(ytransformation, k)! 72
        call iterate(yselected_basins, k)! 73
        call iterate(yobjective_function, k)! 74
        call iterate(yfirst, k)! 75
        call iterate(ylast, k)! 76
        call iterate(ystep, k)! 77
        call iterate(ystates, k)! 78
        ylabels = ylabels2
    end subroutine
end module