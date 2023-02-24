module mod_parameter

    implicit none

    type :: parameter
        real :: value = 0
        real :: lower = 0
        real :: upper = 0
        real :: opti = 0
        real :: sameas = 0
    end type

end module mod_parameter