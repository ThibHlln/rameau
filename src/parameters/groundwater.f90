module mod_groundwater
    use mod_groundwater_reservoir
    use mod_storage
    use mod_parameter

    type :: groundwater
        integer :: watertable_reservoir = 0.
        real :: weight = 0.
        type(parameter) :: base_level = parameter( &
            value=0, opti=0, sameas=0, min=0, max=50 &
        )
        type(storage) :: storage
        type(groundwater_reservoir), allocatable :: res(:)
    end type
end module mod_groundwater