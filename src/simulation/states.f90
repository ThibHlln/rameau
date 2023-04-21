module states
    use mod_output
    implicit none

    type :: states
        type(output), allocatable :: groundwater(:)
        type(output) :: thornthewaite(:)
        type(output) :: edijatno(:)
        type(output) :: snow(:)
    end type

end module