module mod_pumping
    use mod_pumping_reservoir

    type :: pumping
        type(pumping_reservoir) :: river
    end type
end module mod_pumping