module mod_simulation
    use mod_input
    use mod_tree
    use mod_ridge_regression
    use mod_outputs_control
    use mod_inputs_control

    implicit none

    type :: simulation
        type(input) :: rainfall
        type(input) :: pet
        type(input) :: riverpumping
        type(tree) :: basin_tree
        integer :: ntimesteps
        type(timedelta), allocatable :: deltat(:)
        real, allocatable :: area(:)
    contains
        procedure :: run
        procedure :: init
        procedure :: input_correction
        procedure :: production_function
        procedure :: transfer_function
        procedure :: riverflow_accumulation
        procedure :: riverflow_sum
        procedure :: correlation_riverflow
        procedure :: correlation_watertable
        procedure, private :: delayed_data
    end type

contains

    subroutine init(self, arg_rain, arg_pet, arg_basin)
        class(simulation), intent(inout) :: self
        type(input), intent(in) :: arg_rain
        type(input), intent(in) :: arg_pet
        type(tree), intent(in) :: arg_basin

        self%rainfall = arg_rain
        self%pet = arg_pet
        self%basin_tree = arg_basin
        self%ntimesteps = arg_rain%ntimesteps
        self%area = self%basin_tree%basins(:)%river%area%value 

        allocate(self%deltat(self%ntimesteps))
        self%deltat(:self%ntimesteps - 1) = self%rainfall%dates(2:) - self%rainfall%dates(:self%ntimesteps-1)
        self%deltat(self%ntimesteps) = self%deltat(self%ntimesteps - 1)

        if (allocated(riverpumping%data)) then
            self%riverpumping = riverpumping
        else
            self%basin_tree%basins(:)%pumping%river%coefficient%opti = 0
            self%basin_tree%basins(:)%pumping%river%halflife_fall%time%opti = 0
            self%basin_tree%basins(:)%pumping%river%halflife_rise%time%opti = 0
        endif

    end subroutine init

    subroutine run(self, it)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: it

        integer :: i, j
        real, allocatable :: tmp(:)

        allocate(tmp(self%ntimesteps))

        ! Corrections of inputs
        call self%input_correction()

        ! Loop basin and time step
        do j = 1, self%basin_tree%nbasin
            if (.not. self%basin_tree%basins(j)%is_confluence) then
                associate( &
                    bas => self%basin_tree%basins(j), &
                    nres => self%basin_tree%basins(j)%gw%watertable_reservoir)
                do i = 1, self%ntimesteps
                    call self%production_function(i, j)
                    call self%transfer_function(i, j)

                    tmp(i) = runoff%data(i, j)

                    if ((trim(bas%transfer%overflow%loss) /= "loss") .and. &
                        (trim(bas%transfer%overflow%loss) /= "groundwater")) then
                        tmp(i) = tmp(i) + runoff_overflow%data(i, j)
                    endif

                    tmp(i) = tmp(i) + &
                        sum(baseflow%data(i, j)) + &
                        sum(gw_overflow%data(i, j)) + &
                        sum(exchanges_flow%data(i, j))

                    riverflow_local%data(i, j) = &
                        bas%river%concentration%delayed_flow(tmp, i)
                enddo

                if (it > 0) then
                    call self%correlation_watertable( &
                        j, groundwaterobs%data(:, j), &
                        groundwaterobs%nodata &
                    )
                endif

                watertable%data(:, j) = bas%gw%base_level%value + &
                    (gw_state(nres)%data(:, j) / 1000.) * & ! mm to m
                    1 / (bas%gw%storage%coefficient%value / 100.)

                end associate
            endif
        enddo

        call self%riverflow_accumulation(it)
    end subroutine run

    subroutine input_correction(self)
        class(simulation), intent(inout) :: self

        integer :: i, j

        associate(basins => self%basin_tree%basins)

        do i = 1, self%basin_tree%nbasin
            call basins(i)%river%concentration%init()
            call basins(i)%river%propagation%init()
            call basins(i)%pumping%river%halflife_fall%init(self%deltat)
            call basins(i)%pumping%river%halflife_rise%init(self%deltat)
            call basins(i)%transfer%halflife%init(self%deltat)
            call basins(i)%transfer%overflow%halflife%init(self%deltat, "nomonth")
            do j = 1, size(basins(i)%gw%res)
                call basins(i)%gw%res(j)%halflife%init(self%deltat)
                call basins(i)%gw%res(j)%overflow%halflife%init(self%deltat)
            enddo
        enddo

        do i = 1, self%ntimesteps
            self%rainfall%data(i, :) = rainfall%data(i, :) * (1 + basins(:)%correction%rainfall%value / 100.)
            self%pet%data(i, :) = pet%data(i, :) * (1 + basins(:)%correction%pet%value / 100.)
            do j = 1, self%basin_tree%nbasin
                if (allocated(self%riverpumping%data)) then
                    call basins(j)%pumping%river%pumping_budget( &
                        i, riverpumping%data(i, j), self%riverpumping%data(i, j) &
                    )
                endif
            enddo
        enddo

        where(basins(:)%river%area%opti == 0) basins(:)%river%area%value = &
            self%area * (1 + basins(:)%correction%area%value / 100.)

        end associate
    end subroutine input_correction

    subroutine production_function(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        real :: etr_thorn
        real :: etr_edij

        real :: pet_edijatno
        real :: rain_edijatno

        etr_thorn = 0.
        etr_edij = 0.

        associate( &
            basins => self%basin_tree%basins, &
            thmax => basins(ibas)%thornthewaite%capacity%value, &
            edmax => basins(ibas)%edijatno%capacity%value &
        )

        if (thmax > 0) then
            call basins(ibas)%thornthewaite%production( &
                self%rainfall%data(istep, ibas), self%pet%data(istep, ibas), &
                total_runoff%data(istep, ibas), etr_thorn, &
                upet%data(istep, ibas))
        endif
        if (edmax > 0) then
            if (thmax > 0) then
                pet_edijatno = upet%data(istep, ibas)
                rain_edijatno = total_runoff%data(istep, ibas)
            else
                pet_edijatno = self%pet%data(istep, ibas)
                rain_edijatno = self%rainfall%data(istep, ibas)
            endif
            call basins(ibas)%edijatno%production( &
                rain_edijatno, pet_edijatno, &
                total_runoff%data(istep, ibas), etr_edij, &
                upet%data(istep, ibas))
        endif

        if ((thmax == 0) .and. (edmax == 0)) then
            call basins(ibas)%thornthewaite%production( &
                self%rainfall%data(istep, ibas), self%pet%data(istep, ibas), &
                total_runoff%data(istep, ibas), etr_thorn, &
                upet%data(istep, ibas))
        endif

        end associate

        aet%data(istep, ibas) = etr_thorn + etr_edij
    end subroutine production_function

    subroutine transfer_function(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        real :: seepage_gw
        real :: flow
        integer :: i

        associate(bas => self%basin_tree%basins(ibas))

        if (bas%transfer%runoffseepage%value > 0) then
            call bas%transfer%transfer( &
                istep, total_runoff%data(istep, ibas), &
                runoff%data(istep, ibas), seepage%data(istep, ibas), &
                runoff_overflow%data(istep, ibas) &
            )
            seepage_gw = seepage%data(istep, ibas)
            if (trim(bas%transfer%overflow%loss) == "groundwater") then
                seepage_gw = seepage_gw + runoff_overflow%data(istep, ibas)
            endif
            do i = 1, self%basin_tree%ngw_reservoir
                call bas%gw%res(i)%drain( &
                    istep, seepage_gw, flow, &
                    gw_overflow(i)%data(istep, ibas), &
                    gw_state(i)%data(istep, ibas) &
                )
                call bas%gw%res(i)%get_baseflow(flow, baseflow(i)%data(istep, ibas))
                call bas%gw%res(i)%get_drainage(flow, drainage(i)%data(istep, ibas))
                call bas%gw%res(i)%ext_drain( &
                    baseflow(i)%data(istep, ibas), &
                    exchanges_flow(i)%data(istep, ibas) &
                )
                seepage_gw = drainage(i)%data(istep, ibas)
            enddo
        else
            runoff%data(istep, ibas) = total_runoff%data(istep, ibas)
            seepage%data(istep, ibas) = 0.
            runoff_overflow%data(istep, ibas) = 0.
            do i = 1, self%basin_tree%ngw_reservoir
                baseflow(i)%data(istep, ibas) = 0.
                exchanges_flow(i)%data(istep, ibas) = 0.
                gw_state(i)%data(istep, ibas) = 0.
                gw_overflow(i)%data(istep, ibas) = 0.
            enddo
        endif

        end associate
    end subroutine

    subroutine riverflow_accumulation(self, it)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: it

        integer :: i, j, k
        logical, allocatable :: mask(:)
        real, allocatable :: rdelay(:, :)
        real, allocatable :: delayed_riverflow(:)

        associate(basins => self%basin_tree%basins)

        allocate(mask(self%basin_tree%nbasin))
        allocate(rdelay(self%ntimesteps, self%basin_tree%nbasin))
        allocate(delayed_riverflow(self%ntimesteps))

        rdelay(:, :) = 0.0
        do i = 1, maxval(basins%strahler_order)
            mask(:) = .false.
            where(basins(:)%strahler_order == i) mask(:) = .true.
            do while (any(mask))
                do j = 1, self%basin_tree%nbasin
                    if (mask(j)) then
                        if (basins(j)%is_source) then
                            if (it > 0) then
                                call self%correlation_riverflow( &
                                    j, riverobs%data(:, j), &
                                    riverobs%nodata &
                                )
                            endif
                            call self%riverflow_sum(j)
                            mask(j) = .false.
                        else if (.not. all(mask(basins(j)%iupstream))) then
                            rdelay(:, 1:size(basins(j)%iupstream)) = self%delayed_data(j)
                            delayed_riverflow = sum(rdelay(:, 1:size(basins(j)%iupstream)), dim=2)
                            if (it > 0) then
                                call self%correlation_riverflow( &
                                    j, riverobs%data(:, j) - delayed_riverflow, &
                                    riverobs%nodata &
                                )
                            endif
                            call self%riverflow_sum(j)
                            riverflow%data(:, j) = riverflow%data(:, j) + delayed_riverflow
                            mask(j) = .false.
                        endif
                    endif
                enddo
            enddo
        enddo

        end associate
    end subroutine riverflow_accumulation

    subroutine riverflow_sum(self, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: ibas

        associate( &
            basins => self%basin_tree%basins, &
            flow => riverflow%data(:, ibas), &
            dt => self%deltat(:)%total_seconds() &
        )

        flow = basins(ibas)%river%area%value * 1e+3 * riverflow_local%data(:, ibas) / dt ! mm/dt => m3/s and km2 => m2
        if (allocated(self%riverpumping%data)) then
            flow = flow + &
                basins(ibas)%pumping%river%coefficient%value * self%riverpumping%data(:, ibas)
        endif
        where(flow < basins(ibas)%river%minimum_riverflow%value) flow = basins(ibas)%river%minimum_riverflow%value

        end associate
    end subroutine riverflow_sum

    subroutine correlation_riverflow(self, ibas, y, nodata)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: y(:)
        integer, intent(in) :: nodata

        type(ridge_regression) :: ridge
        real, allocatable :: x(:, :)
        integer :: n, m
        integer :: i, j
        integer :: ipos_area = 0
        integer :: ipos_pump_coef = 0
        integer :: ipos_min_flow = 0
        real :: r
        
        associate( &
            basins => self%basin_tree%basins, &
            dt => self%deltat(:)%total_seconds() &
        )

        n = 0

        if (basins(ibas)%river%area%opti == 1) then
            n = n + 1
            ipos_area = n
        endif
        if (basins(ibas)%pumping%river%coefficient%opti == 1) then
            n = n + 1
            ipos_pump_coef = n
        endif
        if (basins(ibas)%river%minimum_riverflow%opti == 1) then
            n = n + 1
            ipos_min_flow = n
            if (basins(ibas)%river%area%opti == 0) then
                n = n + 1
                ipos_area = n
            endif
        endif

        if (n == 0) then
            return
        endif
        
        m = count((y(:) /= nodata))

        allocate(ridge%x(n))
        do i = 1, n
            allocate(ridge%x(i)%value(m))
        enddo
        allocate(ridge%y%value(m))
        allocate(ridge%ys%value(m))
        allocate(ridge%s(n))

        ridge%y%value = pack(y(:), y(:) /= nodata)

        if (ipos_area > 0) then
            ridge%x(ipos_area)%value = pack( &
                riverflow_local%data(:, ibas), y(:) /= nodata &
            )
        endif
        if (ipos_pump_coef > 0) then
            ridge%x(ipos_pump_coef)%value = pack( &
                self%riverpumping%data(:, ibas), y(:) /= nodata &
            )
        endif
        if (ipos_min_flow > 0) then
            ridge%x(ipos_min_flow)%value = [(1, i=1, m)]
        endif

        call ridge%standardize()
        if (basins(ibas)%pumping%river%coefficient%opti == 1) then
            call ridge%quasi_newton_ridge(0.5, 0.1, 100, r)
        else
            call ridge%quasi_newton_ridge(0., 0., 0, r)
        endif
        call ridge%destandardize()

        if (basins(ibas)%river%area%opti == 1) then
            basins(ibas)%river%area%value = ridge%s(ipos_area)  * 1e-3 * dt(1) ! m3/mm to km2
        endif
        if (basins(ibas)%river%minimum_riverflow%opti == 1) then
            basins(ibas)%river%minimum_riverflow%value = max(ridge%s(ipos_min_flow), 0.)
        endif
        if (basins(ibas)%pumping%river%coefficient%opti == 1) then
            basins(ibas)%pumping%river%coefficient%value = ridge%s(ipos_pump_coef)
        endif

        end associate
    end subroutine correlation_riverflow

    subroutine correlation_watertable(self, ibas, y, nodata)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: y(:)
        integer, intent(in) :: nodata

        type(ridge_regression) :: ridge
        real, allocatable :: x(:, :)
        integer :: n, m
        integer :: i, j
        integer :: ipos_storage = 0
        integer :: ipos_base_level = 0
        real :: r


        associate(basins => self%basin_tree%basins, &
            nres => self%basin_tree%basins(ibas)%gw%watertable_reservoir)

        n = 0

        if (basins(ibas)%gw%storage%opti_regression) then
            n = n + 1
            ipos_storage = n
        endif
        if (basins(ibas)%gw%base_level%opti == 1) then
            n = n + 1
            ipos_base_level = n
            if (.not. basins(ibas)%gw%storage%opti_regression) then
                n = n + 1
                ipos_storage = n
            endif
        endif

        if (n == 0) then
            return
        endif
        
        m = count((y(:) /= nodata))

        allocate(ridge%x(n))
        do i = 1, n
            allocate(ridge%x(i)%value(m))
        enddo
        allocate(ridge%y%value(m))
        allocate(ridge%ys%value(m))
        allocate(ridge%s(n))

        ridge%y%value = pack(y(:), y(:) /= nodata)

        if (ipos_storage > 0) then
            ridge%x(ipos_storage)%value = pack( &
                gw_state(nres)%data(:, ibas), y(:) /= nodata &
            )
        endif
        if (ipos_base_level > 0) then
            ridge%x(ipos_base_level)%value = [(1, i=1, m)]
        endif

        call ridge%standardize()
        call ridge%quasi_newton_ridge(0., 0., 0, r)
        call ridge%destandardize()

        if (basins(ibas)%gw%base_level%opti == 1) then
            basins(ibas)%gw%base_level%value = ridge%s(ipos_base_level)
        endif
        if (basins(ibas)%gw%storage%opti_regression) then
            basins(ibas)%gw%storage%coefficient%value = max(1. / (1000 * ridge%s(ipos_storage)), 0.) * 100
        endif

        end associate
    end subroutine correlation_watertable

    function delayed_data(self, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: ibas

        integer :: i, j
        real, allocatable :: delayed_data(:, :)

        associate(basins => self%basin_tree%basins)

        allocate(delayed_data(self%ntimesteps, size(basins(ibas)%iupstream)))
        do i = 1, self%ntimesteps
            do j = 1, size(basins(ibas)%iupstream)
                delayed_data(i, j) = basins(ibas)%river%propagation%delayed_flow( &
                    riverflow%data(:, basins(ibas)%iupstream(j)), i &
                )
            enddo
        enddo

        end associate
    end function delayed_data

end module mod_simulation
