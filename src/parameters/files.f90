module mod_files
    type :: files
        character(len=:), allocatable :: rainfall
        character(len=:), allocatable :: pet
        character(len=:), allocatable :: snow
        character(len=:), allocatable :: temperature
        character(len=:), allocatable :: tree
        character(len=:), allocatable :: riverobs
        character(len=:), allocatable :: riverpumping
        character(len=:), allocatable :: groundwaterobs
        character(len=:), allocatable :: groundwaterpumping
        character(len=:), allocatable :: states
    end type
end module mod_files
