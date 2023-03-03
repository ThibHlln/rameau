module mod_simulation
    use mod_input
    use mod_basin_tree
    use mod_config
    use mod_ridge_regression

    implicit none

    type :: Simulation
        type(Input) :: rainfall
        type(Input) :: pet
        type(Input) :: riverpumping
        type(BasinTree) :: basin_tree
        integer :: ntimesteps
    contains
        procedure :: run
        procedure :: init
        procedure :: input_correction
        procedure :: production_function
        procedure :: transfer_function
        procedure :: riverflow_accumulation
        procedure :: riverflow_sum
        procedure :: correlation
        procedure, private :: delayed_data
    end type

contains

    subroutine init(self, arg_rain, arg_pet, arg_basin)
        class(Simulation), intent(inout) :: self
        type(Input), intent(in) :: arg_rain
        type(Input), intent(in) :: arg_pet
        type(BasinTree), intent(in) :: arg_basin

        self%rainfall = arg_rain
        self%pet = arg_pet
        self%basin_tree = arg_basin
        self%ntimesteps = arg_rain%ntimesteps
    end subroutine init

    subroutine input_correction(self)
        class(Simulation), intent(inout) :: self

        integer :: i, j

        associate(basins => self%basin_tree%basins)

        do i = 1, self%basin_tree%nbasin
            call basins(i)%concentration%init()
            call basins(i)%propagation%init()
            call basins(i)%rivpumping_reservoir%halflife_fall%init(deltat)
            call basins(i)%rivpumping_reservoir%halflife_rise%init(deltat)
            call basins(i)%transfer_reservoir%halflife%init(deltat)
        enddo

        do i = 1, self%ntimesteps
            self%rainfall%data(i, :) = rainfall%data(i, :) * (1 + basins(:)%correction_rainfall%value / 100.)
            self%pet%data(i, :) = pet%data(i, :) * (1 + basins(:)%correction_pet%value / 100.)
            do j = 1, self%basin_tree%nbasin
                if (allocated(self%riverpumping%data)) then
                    call basins(j)%rivpumping_reservoir%pumping_budget( &
                        i, riverpumping%data(i, j), self%riverpumping%data(i, j) &
                    )
                endif
            enddo
        enddo

        where(basins(:)%area%opti == 0) basins(:)%area%value = &
            basin_tree%basins(:)%area%value * (1 + basins(:)%correction_area%value / 100.)

        end associate
    end subroutine input_correction

    subroutine run(self, it)
        class(Simulation), intent(inout) :: self
        integer, intent(in) :: it

        integer :: i, j
        real, allocatable :: tmp(:)

        allocate(tmp(self%ntimesteps))
        ! Corrections of inputs
        call self%input_correction()

        ! Loop basin and time step
        do j = 1, self%basin_tree%nbasin
            if (.not. self%basin_tree%basins(j)%is_confluence) then
                associate(bas => self%basin_tree%basins(j))
                do i = 1, self%ntimesteps
                    call self%production_function(i, j)
                    call self%transfer_function(i, j)
                    tmp(i) = runoff%data(i, j) + seepage%data(i, j)
                    riverflow_local%data(i, j) = bas%concentration%delayed_flow(tmp, i)
                enddo
                end associate
            endif
        enddo

        call self%riverflow_accumulation(it)
    end subroutine run

    subroutine production_function(self, istep, ibas)
        class(Simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        real :: etr_thorn
        real :: etr_edij

        real :: pet_edijatno
        real :: rain_edijatno

        etr_thorn = 0.
        etr_edij = 0.

        associate(basins => self%basin_tree%basins)
        if (basins(ibas)%thornthewaite_reservoir%capacity%value > 0) then
            call basins(ibas)%thornthewaite_reservoir%production( &
                self%rainfall%data(istep, ibas), self%pet%data(istep, ibas), &
                total_runoff%data(istep, ibas), etr_thorn, &
                upet%data(istep, ibas))
        endif
        if (basins(ibas)%edijatno_reservoir%capacity%value > 0) then
            if (basins(ibas)%thornthewaite_reservoir%capacity%value > 0) then
                pet_edijatno = upet%data(istep, ibas)
                rain_edijatno = total_runoff%data(istep, ibas)
            else
                pet_edijatno = self%pet%data(istep, ibas)
                rain_edijatno = self%rainfall%data(istep, ibas)
            endif
            call basins(ibas)%edijatno_reservoir%production( &
                rain_edijatno, pet_edijatno, &
                total_runoff%data(istep, ibas), etr_edij, &
                upet%data(istep, ibas))
        endif

        if ((basins(ibas)%thornthewaite_reservoir%capacity%value == 0) &
            .and. (basins(ibas)%edijatno_reservoir%capacity%value == 0)) then
            call basins(ibas)%thornthewaite_reservoir%production( &
                self%rainfall%data(istep, ibas), self%pet%data(istep, ibas), &
                total_runoff%data(istep, ibas), etr_thorn, &
                upet%data(istep, ibas))
        endif
        end associate

        aet%data(istep, ibas) = etr_thorn + etr_edij
    end subroutine production_function

    subroutine transfer_function(self, istep, ibas)
        class(Simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        associate(basins => self%basin_tree%basins)
        if (basins(ibas)%transfer_reservoir%runoffseepage%value > 0) then
            call basins(ibas)%transfer_reservoir%transfer( &
                istep, total_runoff%data(istep, ibas), &
                runoff%data(istep, ibas), seepage%data(istep, ibas) &
            )
        else
            runoff%data(istep, ibas) = total_runoff%data(istep, ibas)
            seepage%data(istep, ibas) = 0.
        endif
        end associate
    end subroutine

    subroutine riverflow_accumulation(self, it)
        class(Simulation), intent(inout) :: self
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
                                call self%correlation( &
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
                                call self%correlation( &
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
        class(Simulation), intent(inout) :: self
        integer, intent(in) :: ibas

        associate( &
            basins => self%basin_tree%basins, &
            flow => riverflow%data(:, ibas), &
            dt => deltat(:)%total_seconds() &
        )

        flow = basins(ibas)%area%value * 1e+3 * riverflow_local%data(:, ibas) / dt ! mm/dt => m3/s and km2 => m2
        if (allocated(self%riverpumping%data)) then
            flow = flow + &
                basins(ibas)%rivpumping_reservoir%coefficient%value * self%riverpumping%data(:, ibas)
        endif
        where(flow < basins(ibas)%minimum_riverflow%value) flow = basins(ibas)%minimum_riverflow%value

        end associate

    end subroutine riverflow_sum

    subroutine correlation(self, ibas, y, nodata)
        class(Simulation), intent(inout) :: self
        integer, intent(in) :: ibas
        real, intent(in) :: y(:)
        integer, intent(in) :: nodata

        type(RidgeRegression) :: ridge
        real, allocatable :: x(:, :)
        integer :: n, m
        integer :: i, j
        integer :: ipos_area = 0
        integer :: ipos_pump_coef = 0
        integer :: ipos_min_flow = 0
        real :: r
        
        associate( &
            basins => self%basin_tree%basins, &
            dt => deltat(:)%total_seconds() &
        )

        n = 0

        if (basins(ibas)%area%opti == 1) then
            n = n + 1
            ipos_area = n
        endif
        if (basins(ibas)%rivpumping_reservoir%coefficient%opti == 1) then
            n = n + 1
            ipos_pump_coef = n
        endif
        if (basins(ibas)%minimum_riverflow%opti == 1) then
            n = n + 1
            ipos_min_flow = n
            if (basins(ibas)%area%opti == 0) then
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
        if (basins(ibas)%rivpumping_reservoir%coefficient%opti == 1) then
            call ridge%quasi_newton_ridge(0.5, 0.1, 100, r)
        else
            call ridge%quasi_newton_ridge(0., 0., 0, r)
        endif
        call ridge%destandardize()

        if (basins(ibas)%area%opti == 1) then
            basins(ibas)%area%value = ridge%s(ipos_area)  * 1e-3 * dt(1) ! m3/mm to km2
        endif
        if (basins(ibas)%minimum_riverflow%opti == 1) then
            basins(ibas)%minimum_riverflow%value = max(ridge%s(ipos_min_flow), 0.)
        endif
        if (basins(ibas)%rivpumping_reservoir%coefficient%opti == 1) then
            basins(ibas)%rivpumping_reservoir%coefficient%value = ridge%s(ipos_pump_coef)
        endif

        end associate
    end subroutine correlation

    function delayed_data(self, ibas)
        class(Simulation), intent(inout) :: self
        integer, intent(in) :: ibas

        integer :: i, j
        real, allocatable :: delayed_data(:, :)

        associate(basins => self%basin_tree%basins)

        allocate(delayed_data(self%ntimesteps, size(basins(ibas)%iupstream)))
        do i = 1, self%ntimesteps
            do j = 1, size(basins(ibas)%iupstream)
                delayed_data(i, j) = basins(ibas)%propagation%delayed_flow( &
                    riverflow%data(:, basins(ibas)%iupstream(j)), i &
                )
            enddo
        enddo

        end associate
    end function delayed_data

end module mod_simulation
