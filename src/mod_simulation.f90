module mod_simulation
    use datetime_module

    use mod_input
    use mod_output
    use mod_basin_tree, only : basins, BasinTree

    implicit none
    public

    character(len=:), allocatable :: name
    logical :: meteo_files = .false.
    character(len=:), allocatable :: file_rainfall
    character(len=:), allocatable :: file_pet

    class(Input), allocatable :: rainfall
    class(Input), allocatable :: pet

    type(Output) :: runoff
    type(Output) :: aet
    type(Output) :: upet
    type(Output) :: riverflow
    type(Output) :: riverflow_local

    type(BasinTree) :: basin_tree

    type(timedelta), allocatable :: deltat(:)

    private :: delayed_data

contains

    subroutine data_correction()
        integer :: i

        do i = 1, rainfall%ntimesteps
            rainfall%data(i, :) = rainfall%data(i, :) * (1 + basins(:)%correction_rainfall%value / 100.)
            pet%data(i, :) = pet%data(i, :) * (1 + basins(:)%correction_pet%value / 100.)
        enddo
        basins(:)%area%value = basins(:)%area%value * (1 + basins(:)%correction_area%value / 100.)

        basins(:)%area%value = basins(:)%area%value * 1e6 ! km² to m²
        
    end subroutine data_correction

    subroutine runoff_production(ibas, istep)
        integer, intent(in) :: ibas
        integer, intent(in) :: istep

        real :: pet_edijatno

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
    end subroutine runoff_production

    subroutine riverflow_accumulation()
        integer :: i, j, k
        logical :: mask(basin_tree%nbasin)
        real :: rdelay(rainfall%ntimesteps, basin_tree%nbasin)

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
                        else if (.not. all(mask(basins(j)%id_upstream))) then
                            rdelay(:, 1:size(basins(j)%id_upstream)) = delayed_data( &
                                basins(j)%id_upstream, j &
                            )
                            riverflow%data(:, j) = riverflow_local%data(:, j) + &
                                sum(rdelay(:, 1:size(basins(j)%id_upstream)), dim=2)
                            mask(j) = .false.
                        endif
                    endif
                enddo
            enddo
        enddo
    end subroutine riverflow_accumulation

    function delayed_data(upstream, ibas)
        integer, intent(in) :: upstream(:)
        integer, intent(in) :: ibas
        integer :: i, j
        real :: delayed_data(rainfall%ntimesteps, size(upstream))

        do i = 1, rainfall%ntimesteps
            do j = 1, size(upstream)
                delayed_data(i, j) = basins(ibas)%propagation%delayed_flow( &
                    riverflow%data(:, upstream(j)), i &
                )
            enddo
        enddo

    end function delayed_data

end module mod_simulation