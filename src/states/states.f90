module mod_states
    implicit none

    type :: states
        real, allocatable :: h_groundwater(:)
        real :: h_transfer
        real :: h_thornthwaite
        real :: h_edijatno
        real :: h_snow
        real :: r_snow
    end type
end module mod_states