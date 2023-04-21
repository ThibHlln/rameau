module mod_simulation
    use mod_input
    use mod_tree
    use mod_ridge_regression
    use mod_outputs_control
    use mod_inputs_control
    use mod_criteria

    implicit none

    type :: simulation
        type(input) :: rainfall
        type(input) :: pet
        type(input) :: riverpumping
        type(input) :: groundwaterpumping
        type(input) :: temperature
        type(input) :: snow
        type(tree) :: basin_tree
        integer :: ntimesteps
        type(timedelta), allocatable :: deltat(:)
        real, allocatable :: area(:)
        logical, allocatable :: mask(:)
        real, allocatable :: rdelay(:, :)
        real, allocatable :: delayed_riverflow(:)
    contains
        procedure :: init
        procedure :: local_run
        procedure :: run
        procedure :: input_correction
        procedure :: production_function
        procedure :: transfer_function
        procedure :: riverflow_accumulation
        procedure :: watertable_simulation
        procedure :: riverflow_sum
        procedure :: delayed_data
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

        if (allocated(self%mask)) deallocate(self%mask)
        if (allocated(self%rdelay)) deallocate(self%rdelay)
        if (allocated(self%delayed_riverflow)) deallocate(self%delayed_riverflow)
        allocate(self%mask(self%basin_tree%nbasin))
        allocate(self%rdelay(self%ntimesteps, self%basin_tree%nbasin))
        allocate(self%delayed_riverflow(self%ntimesteps))

        if (allocated(self%deltat)) deallocate(self%deltat)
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

        if (allocated(groundwaterpumping%data)) then
            self%groundwaterpumping = groundwaterpumping
        else
            self%basin_tree%basins(:)%pumping%gw%coefficient%opti = 0
            self%basin_tree%basins(:)%pumping%gw%halflife_fall%time%opti = 0
            self%basin_tree%basins(:)%pumping%gw%halflife_rise%time%opti = 0
        endif

        if (allocated(temperature%data)) then
            self%temperature = temperature
            if (allocated(snow%data)) then
                self%snow = snow
            endif
        else
            self%basin_tree%basins(:)%snow%correction%temperature%opti = 0
            self%basin_tree%basins(:)%snow%correction%evaporation%opti = 0
            self%basin_tree%basins(:)%snow%correction%rainfall_melting%opti = 0
            self%basin_tree%basins(:)%snow%degree_day%coefficient%opti = 0
            self%basin_tree%basins(:)%snow%degree_day%temperature%opti = 0
            self%basin_tree%basins(:)%snow%max_retention%opti = 0
            self%basin_tree%basins(:)%snow%soil_melting%opti = 0
        endif

    end subroutine init

    subroutine run(self)
        class(simulation), intent(inout) :: self

        call self%local_run()
        call self%watertable_simulation()
        call self%riverflow_accumulation()
    end subroutine run

    subroutine local_run(self)
        class(simulation), intent(inout) :: self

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

                end associate
            endif
        enddo
    end subroutine local_run

    subroutine watertable_simulation(self)
        class(simulation), intent(inout) :: self

        integer :: j

        do j = 1, self%basin_tree%nbasin
            associate(bas => self%basin_tree%basins(j), &
                nres => self%basin_tree%basins(j)%gw%watertable_reservoir)

            watertable%data(:, j) = bas%gw%base_level%value + &
                (gw_state(nres)%data(:, j) / 1000.) * & ! mm to m
                1 / (bas%gw%storage%coefficient%value / 100.)
            
            if (allocated(self%groundwaterpumping%data)) then
                watertable%data(:, j) = watertable%data(:, j) + &
                    bas%pumping%gw%coefficient%value * self%groundwaterpumping%data(:, j)
            endif

            end associate
        enddo
    end subroutine watertable_simulation

    subroutine input_correction(self)
        class(simulation), intent(inout) :: self

        integer :: i, j

        associate(basins => self%basin_tree%basins)

        do i = 1, self%basin_tree%nbasin
            call basins(i)%river%concentration%init()
            call basins(i)%river%propagation%init()
            call basins(i)%pumping%river%halflife_fall%init(self%deltat)
            call basins(i)%pumping%river%halflife_rise%init(self%deltat)
            call basins(i)%pumping%gw%halflife_fall%init(self%deltat)
            call basins(i)%pumping%gw%halflife_rise%init(self%deltat)
            call basins(i)%transfer%halflife%init(self%deltat)
            call basins(i)%transfer%overflow%halflife%init(self%deltat, "nomonth")
            do j = 1, size(basins(i)%gw%res)
                call basins(i)%gw%res(j)%halflife%init(self%deltat)
                call basins(i)%gw%res(j)%overflow%halflife%init(self%deltat)
            enddo
            call basins(i)%snow%init(self%deltat)
        enddo

        do i = 1, self%ntimesteps
            self%rainfall%data(i, :) = rainfall%data(i, :) * &
                (1 + basins(:)%correction%rainfall%value / 100.)
            self%pet%data(i, :) = pet%data(i, :) * &
                (1 + basins(:)%correction%pet%value / 100.)
            do j = 1, self%basin_tree%nbasin
                if (allocated(self%riverpumping%data)) then
                    call basins(j)%pumping%river%pumping_budget( &
                        i, riverpumping%data(i, j), &
                        self%riverpumping%data(i, j) &
                    )
                endif
                if (allocated(self%groundwaterpumping%data)) then
                    call basins(j)%pumping%gw%pumping_budget( &
                        i, groundwaterpumping%data(i, j), &
                        self%groundwaterpumping%data(i, j) &
                    )
                endif
            enddo
        enddo

        if (allocated(temperature%data)) then
            do j = 1, self%basin_tree%nbasin
                self%temperature%data(:, j) = temperature%data(:, j) + &
                        basins(j)%snow%correction%temperature%value
            enddo
            if (.not. allocated(snow%data)) then
                self%snow = self%temperature
                where(self%temperature%data < 0) self%snow%data(:,:) = self%rainfall%data(:,:)
                where(self%temperature%data < 0) self%rainfall%data(:,:) = 0.0
                where(self%temperature%data >= 0) self%snow%data(:,:) = 0.0
            endif
        endif

        where(basins(:)%river%area%opti == 0) basins(:)%river%area%value = &
            self%area * (1 + basins(:)%correction%area%value / 100.)

        end associate
    end subroutine input_correction

    subroutine production_function(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        real :: aet_thorn
        real :: aet_edij

        real :: rain_soil
        real :: pet_soil
        real :: runoff_soil
        real :: upet_soil

        real :: pet_snow
        real :: rain_snow
        real :: aet_snow
        real :: soil_melt_snow
        real :: melt_snow
        real :: upet_snow
        real :: runoff_snow


        aet_thorn = 0.
        aet_edij = 0.
        rain_soil = 0.
        pet_soil = 0.
        runoff_soil = 0.
        upet_soil = 0.

        associate( &
            basins => self%basin_tree%basins, &
            thmax => basins(ibas)%thornthwaite%capacity%value, &
            edmax => basins(ibas)%edijatno%capacity%value &
        )

        if (allocated(temperature%data)) then
            call basins(ibas)%snow%production(istep, &
                self%rainfall%data(istep, ibas), self%pet%data(istep, ibas), &
                self%snow%data(istep, ibas), self%temperature%data(istep, ibas), &
                soil_melt_snow, melt_snow, runoff_snow, &
                aet_snow, upet_snow &
            )
            pet_soil = upet_snow
            if (basins(ibas)%snow%h > 0) then
                rain_soil = soil_melt_snow
            else
                rain_soil = soil_melt_snow + self%rainfall%data(istep, ibas)
            endif
        else
            runoff_snow = 0
            melt_snow = 0
            pet_soil = self%pet%data(istep, ibas)
            rain_soil = self%rainfall%data(istep, ibas)
        endif

        if (thmax > 0) then
            call basins(ibas)%thornthwaite%production( &
                rain_soil, pet_soil, runoff_soil, aet_thorn, upet_soil &
            )
        endif
        if (edmax > 0) then
            if (thmax > 0) then
                rain_soil = runoff_soil
                pet_soil = upet_soil
            endif
            call basins(ibas)%edijatno%production( &
                rain_soil, pet_soil, runoff_soil, aet_edij, upet_soil &
            )
        endif
        if ((thmax == 0) .and. (edmax == 0)) then
            call basins(ibas)%thornthwaite%production( &
                rain_soil, pet_soil, runoff_soil, aet_thorn, upet_soil &
            )
        endif

        total_runoff%data(istep, ibas) = runoff_soil + melt_snow + runoff_snow
        upet%data(istep, ibas) =  upet_soil
        aet%data(istep, ibas) = aet_thorn + aet_edij + aet_snow

        end associate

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

    subroutine riverflow_accumulation(self)
        class(simulation), intent(inout) :: self

        integer :: i, j, k

        associate(basins => self%basin_tree%basins)

        self%rdelay(:, :) = 0.0
        do i = 1, maxval(basins%strahler_order)
            self%mask(:) = .false.
            where(basins(:)%strahler_order == i) self%mask(:) = .true.
            do while (any(self%mask))
                do j = 1, self%basin_tree%nbasin
                    if (self%mask(j)) then
                        if (basins(j)%is_source) then
                            call self%riverflow_sum(j)
                            self%mask(j) = .false.
                        else if (.not. all(self%mask(basins(j)%iupstream))) then
                            self%rdelay(:, 1:size(basins(j)%iupstream)) = &
                                self%delayed_data(j)
                            self%delayed_riverflow = &
                                sum(self%rdelay(:, 1:size(basins(j)%iupstream)), dim=2)
                            call self%riverflow_sum(j)
                            riverflow%data(:, j) = riverflow%data(:, j) + &
                                self%delayed_riverflow
                            self%mask(j) = .false.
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
