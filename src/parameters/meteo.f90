module mod_meteo
    type :: meteo
        integer, allocatable :: zones(:)
        real, allocatable :: weights(:)
    end type
end module mod_meteo