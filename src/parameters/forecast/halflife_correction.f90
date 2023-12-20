module mod_halflife_correction
    use mod_halflife_parameter

    type :: halflife_correction
        type(halflife_parameter) :: groundwater
        type(halflife_parameter) :: river
    end type
end module
