module mod_states
    use mod_output
    implicit none

    type :: states
        real, allocatable :: groundwater(:)
        real :: thornthewaite
        real :: edijatno
        real :: snow
    end type

end module mod_states