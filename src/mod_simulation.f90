module mod_simulation
    use datetime_module

    use mod_input
    use mod_output
    use mod_basin_tree

    character(len=:), allocatable :: name
    logical :: meteo_files = .false.

    character(len=:), allocatable :: file_rainfall
    character(len=:), allocatable :: file_pet
    character(len=:), allocatable :: file_tree

    type(datetime), public :: starting_date
    integer, public :: constant_deltat

    type(BasinTree) :: basin_tree

    type(timedelta), allocatable :: deltat(:)

    class(Input), allocatable :: rainfall
    class(Input), allocatable :: pet

    type(Output) :: runoff
    type(Output) :: aet
    type(Output) :: upet
    type(Output) :: riverflow
    type(Output) :: riverflow_local

    private :: delayed_data

contains

    subroutine inputs_correction()
        integer :: i

        associate(basins => basin_tree%basins)
        do i = 1, rainfall%ntimesteps
            rainfall%data(i, :) = rainfall%data(i, :) * (1 + basins(:)%correction_rainfall%value / 100.)
            pet%data(i, :) = pet%data(i, :) * (1 + basins(:)%correction_pet%value / 100.)
        enddo
        basins(:)%area%value = basins(:)%area%value * (1 + basins(:)%correction_area%value / 100.)

        basins(:)%area%value = basins(:)%area%value * 1e6 ! km² to m²
        end associate
        
    end subroutine inputs_correction

    subroutine runoff_production(ibas, istep)
        integer, intent(in) :: ibas
        integer, intent(in) :: istep

        real :: pet_edijatno

        associate(basins => basin_tree%basins)
        if (basins(ibas)%thornthewaite_reservoir%capacity%value > 0) then
            call basins(ibas)%thornthewaite_reservoir%production( &
                rainfall%data(istep, ibas), pet%data(istep, ibas), &
                runoff%data(istep, ibas), aet%data(istep, ibas), &
                upet%data(istep, ibas))
        endif
        if (basins(ibas)%edijatno_reservoir%capacity%value > 0) then
            if (basins(ibas)%thornthewaite_reservoir%capacity%value > 0) then
                pet_edijatno = upet%data(istep, ibas)
            else
                pet_edijatno = pet%data(istep, ibas)
            endif
            call basins(ibas)%edijatno_reservoir%production( &
                rainfall%data(istep, ibas), pet_edijatno, &
                runoff%data(istep, ibas), aet%data(istep, ibas), &
                upet%data(istep, ibas))
        endif
        end associate
    end subroutine runoff_production

    subroutine riverflow_accumulation()
        integer :: i, j, k
        logical, allocatable :: mask(:)
        real, allocatable :: rdelay(:, :)

        associate(basins => basin_tree%basins)

        allocate(mask(basin_tree%nbasin))
        allocate(rdelay(rainfall%ntimesteps, basin_tree%nbasin))
        rdelay(:, :) = 0.0
        do i = 1, maxval(basins%strahler_order)
            mask(:) = .false.
            where(basins(:)%strahler_order == i) mask(:) = .true.
            do while (any(mask))
                do j = 1, basin_tree%nbasin
                    if (mask(j)) then
                        if (basins(j)%is_source) then
                            riverflow%data(:, j) = riverflow_local%data(:, j)
                            mask(j) = .false.
                        else if (.not. all(mask(basins(j)%iupstream))) then
                            rdelay(:, 1:size(basins(j)%iupstream)) = delayed_data( &
                                basins(j)%iupstream, j &
                            )
                            riverflow%data(:, j) = riverflow_local%data(:, j) + &
                                sum(rdelay(:, 1:size(basins(j)%iupstream)), dim=2)
                            mask(j) = .false.
                        endif
                    endif
                enddo
            enddo
        enddo
        end associate
    end subroutine riverflow_accumulation

    function delayed_data(upstream, ibas)
        integer, intent(in) :: upstream(:)
        integer, intent(in) :: ibas
        integer :: i, j
        real, allocatable :: delayed_data(:, :)

        allocate(delayed_data(rainfall%ntimesteps, size(upstream)))

        associate(basins => basin_tree%basins)
        do i = 1, rainfall%ntimesteps
            do j = 1, size(upstream)
                delayed_data(i, j) = basins(ibas)%propagation%delayed_flow( &
                    riverflow%data(:, upstream(j)), i &
                )
            enddo
        enddo
        end associate

    end function delayed_data

end module mod_simulation
