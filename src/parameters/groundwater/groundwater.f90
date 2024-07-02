module mod_groundwater
    use mod_groundwater_reservoir
    use mod_storage
    use mod_parameter

    type :: groundwater
        integer :: observed_reservoir = 1
        real :: weight = 0.
        real, allocatable :: obslim(:)
        type(parameter) :: base_level = parameter( &
            value=0, opti=.false., sameas=0, lower=0, upper=0, bounds=.false. &
        )
        type(storage) :: storage
        type(groundwater_reservoir), allocatable :: res(:)
    end type
end module mod_groundwater