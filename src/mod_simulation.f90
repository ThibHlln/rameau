module mod_simulation
    use mod_input
    use mod_basin_tree
    use mod_config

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
        procedure :: runoff_production
        procedure :: riverflow_accumulation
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
        basins(:)%area%value = basin_tree%basins(:)%area%value * (1 + basins(:)%correction_area%value / 100.)

        basins(:)%area%value = basin_tree%basins(:)%area%value * 1e6 ! km² to m²

        end associate
    end subroutine input_correction

    subroutine run(self)
        class(Simulation), intent(inout) :: self

        integer :: i, j

        ! Corrections of inputs
        call self%input_correction()

        ! Loop basin and time step
        do j = 1, self%basin_tree%nbasin
            if (.not. self%basin_tree%basins(j)%is_confluence) then
                associate(bas => self%basin_tree%basins(j))
                do i = 1, self%ntimesteps
                    call self%runoff_production(i, j)
                    riverflow_local%data(i, j) = &
                        bas%concentration%delayed_flow(runoff%data(:, j), i)
                enddo
                riverflow_local%data(:, j) = riverflow_local%data(:, j) * &
                    bas%area%value * 1e-3 / deltat%total_seconds() ! mm/timestep to m3/s
                end associate
            endif
        enddo

        call self%riverflow_accumulation()

        if (allocated(self%riverpumping%data)) then
            do j = 1, self%basin_tree%nbasin
                associate(bas => self%basin_tree%basins(j))
                where(riverflow%data(:, j) < bas%minimum_riverflow%value) &
                    riverflow%data(:, j) =  bas%minimum_riverflow%value
                riverflow%data(:, j) = riverflow%data(:, j) + &
                    bas%rivpumping_reservoir%coefficient%value * self%riverpumping%data(:, j)
                end associate
            enddo
        endif

    end subroutine run

    subroutine runoff_production(self, istep, ibas)
        class(Simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        real :: pet_edijatno

        associate(basins => self%basin_tree%basins)
        if (basins(ibas)%thornthewaite_reservoir%capacity%value > 0) then
            call basins(ibas)%thornthewaite_reservoir%production( &
                self%rainfall%data(istep, ibas), self%pet%data(istep, ibas), &
                runoff%data(istep, ibas), aet%data(istep, ibas), &
                upet%data(istep, ibas))
        endif
        if (basins(ibas)%edijatno_reservoir%capacity%value > 0) then
            if (basins(ibas)%thornthewaite_reservoir%capacity%value > 0) then
                pet_edijatno = upet%data(istep, ibas)
            else
                pet_edijatno = self%pet%data(istep, ibas)
            endif
            call basins(ibas)%edijatno_reservoir%production( &
                self%rainfall%data(istep, ibas), pet_edijatno, &
                runoff%data(istep, ibas), aet%data(istep, ibas), &
                upet%data(istep, ibas))
        endif
        end associate
    end subroutine runoff_production

    subroutine riverflow_accumulation(self)
        class(Simulation), intent(inout) :: self

        integer :: i, j, k
        logical, allocatable :: mask(:)
        real, allocatable :: rdelay(:, :)

        associate(basins => self%basin_tree%basins)
        allocate(mask(self%basin_tree%nbasin))
        allocate(rdelay(self%ntimesteps, self%basin_tree%nbasin))

        rdelay(:, :) = 0.0
        do i = 1, maxval(basins%strahler_order)
            mask(:) = .false.
            where(basins(:)%strahler_order == i) mask(:) = .true.
            do while (any(mask))
                do j = 1, self%basin_tree%nbasin
                    if (mask(j)) then
                        if (basins(j)%is_source) then
                            riverflow%data(:, j) = riverflow_local%data(:, j)
                            mask(j) = .false.
                        else if (.not. all(mask(basins(j)%iupstream))) then
                            rdelay(:, 1:size(basins(j)%iupstream)) = self%delayed_data(j)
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
