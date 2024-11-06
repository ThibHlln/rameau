module mod_watershed
    use mod_correction
    use mod_pumping
    use mod_thornthwaite_reservoir
    use mod_edijatno_reservoir
    use mod_transfer_reservoir
    use mod_snow_reservoir
    use mod_groundwater
    use mod_forecast_correction
    use mod_ensemble_kalman_filter

    use mod_river
    use mod_meteo

    implicit none

    public

    type :: watershed
        character(len=:), allocatable :: name
        integer :: id_watershed = 1
        integer :: iwatershed = 1
        integer :: id_downstream = 0
        integer :: idownstream = 0
        integer, allocatable :: iupstream(:)

        integer :: strahler_order = 1
        integer :: offset

        logical :: is_source = .false.
        logical :: is_confluence = .false.
        
        type(meteo) :: meteo
        type(forecast_correction) :: forecast

        type(river) :: river
        type(groundwater) :: gw
        
        type(correction) :: correction
        type(thornthwaite_reservoir) :: thornthwaite
        type(edijatno_reservoir) :: edijatno
        type(transfer_reservoir) :: transfer
        type(snow_reservoir) :: snow
        type(pumping) :: pumping
    end type
end module mod_watershed
