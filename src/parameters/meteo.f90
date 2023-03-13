module mod_meteo
    type :: meteo
        real, allocatable :: zones(:)
        real, allocatable :: weights(:)
    end type
end module mod_meteo