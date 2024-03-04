module mod_simulation
    use mod_input
    use mod_tree
    use mod_output_collection
    use mod_input_collection
    use mod_metrics
    use mod_states_collection
    use mod_spinup_settings
    use mod_my_date
    use mod_simulation_settings

    implicit none

    type :: simulation
        type(simulation_settings) :: sim_opts
        class(input_collection), pointer :: inputc
        type(output_collection) :: outputc
        type(input) :: riverpumping
        type(input) :: groundwaterpumping
        type(tree) :: watershed_tree
        integer :: ntimestep
        integer, allocatable :: deltat(:)
        real, allocatable :: area(:)
        real, allocatable :: flow_local(:)
        real :: t_min
        integer :: iend
        procedure(abstract_local_run), pointer :: local_run
    contains
        procedure :: init => init_simulation
        procedure :: input_correction
        procedure :: convert_to_model_obs
        procedure :: apply_spinup
        procedure :: update_inputc
        procedure :: local_riverflow_sum
        procedure :: super_run
        procedure :: run
        procedure :: production_function 
        procedure :: transfer_function
        procedure :: riverflow_sum
        procedure :: watertable_simulation
        procedure :: delayed_data
        procedure :: set_metrics
        procedure :: compute_metrics
        procedure, private :: mask_localobs
        procedure :: set_final_states
    end type

    abstract interface
        subroutine abstract_local_run(self, istart, iend, ibas)
            import simulation
            class(simulation), intent(inout) :: self
            integer, intent(in) :: istart
            integer, intent(in) :: iend
            integer, intent(in) :: ibas
        end subroutine
    end interface

contains

    subroutine init_simulation(self, sim_opts, inputc, outputc, watershed_tree)
        class(simulation), intent(inout) :: self
        type(simulation_settings), intent(in) :: sim_opts
        type(input_collection), target, intent(in) :: inputc
        type(output_collection), intent(in) :: outputc
        type(tree), intent(in) :: watershed_tree

        integer :: i, j
 
        self%sim_opts = sim_opts
        self%outputc = outputc
        self%watershed_tree = watershed_tree
        if (allocated(self%area)) deallocate(self%area)
        allocate(self%area(self%watershed_tree%nwatershed))
        self%area = self%watershed_tree%watersheds%river%area%value 

        self%t_min = 1e+10
        self%watershed_tree%watersheds%thornthwaite%sw_max = 0.0
        self%watershed_tree%watersheds%edijatno%sw_max = 0.0
        self%watershed_tree%watersheds%transfer%h_max = 0.0
        do i = 1, self%watershed_tree%nwatershed
            do j = 1, size(self%watershed_tree%watersheds(i)%gw%res)
                self%watershed_tree%watersheds(i)%gw%res(j)%h_max = 0.0
            enddo
        enddo

        call self%update_inputc(inputc)
    end subroutine 

    subroutine update_inputc(self, inputc)
        class(simulation), intent(inout) :: self
        type(input_collection), target, intent(in) :: inputc

        self%inputc => inputc
        self%ntimestep = self%inputc%rainfall%ntimestep

        if (allocated(self%deltat)) deallocate(self%deltat)
        allocate(self%deltat(self%ntimestep))
        self%deltat = self%inputc%deltat

        if (allocated(self%flow_local)) deallocate(self%flow_local)
        allocate(self%flow_local(self%ntimestep))
        self%flow_local = 0.0

        if (allocated(self%inputc%riverpumping%data)) then
            self%riverpumping = self%inputc%riverpumping
        else
            if (allocated(self%riverpumping%data)) then
                deallocate(self%riverpumping%data)
            endif
        endif

        if (allocated(self%inputc%groundwaterpumping%data)) then
            self%groundwaterpumping = self%inputc%groundwaterpumping
        else
            if (allocated(self%groundwaterpumping%data)) then
                deallocate(self%groundwaterpumping%data)
            endif
        endif
    end subroutine 

    subroutine super_run(self, init_states, istart, iend)
        class(simulation), intent(inout) :: self
        type(states_collection), intent(in) :: init_states
        integer, optional, intent(in) :: istart
        integer, optional, intent(in) :: iend

        integer :: kstart
        integer :: kend
        type(states_collection) :: init_spinup_states

        kstart = self%sim_opts%istarting_date
        kend = self%ntimestep
        if (present(istart)) kstart = istart
        if (present(iend)) kend = iend

        call self%outputc%init_to_zeros()

        call self%apply_spinup(init_states, init_spinup_states)
        call self%run(init_spinup_states, kstart, kend)
    end subroutine 

    subroutine apply_spinup(self, init_states, init_spinup_states)
        class(simulation), intent(inout) :: self
        type(states_collection), intent(in) :: init_states
        type(states_collection), intent(out) :: init_spinup_states

        integer :: i

        init_spinup_states = init_states
        if ((self%sim_opts%spinup_opts%cycles > 0)) then
            do i = 1, self%sim_opts%spinup_opts%cycles
                call self%run( &
                    init_spinup_states, &
                    self%sim_opts%spinup_opts%istarting_date, &
                    self%sim_opts%spinup_opts%iending_date &
                )
                call self%watershed_tree%get_states(init_spinup_states)
            enddo
        endif
    end subroutine

    subroutine input_correction(self)
        class(simulation), intent(inout) :: self

        integer :: i, j

        associate(watersheds => self%watershed_tree%watersheds)
        
        do i = 1, self%watershed_tree%nwatershed
            call watersheds(i)%river%concentration%init()
            call watersheds(i)%river%propagation%init()
            call watersheds(i)%pumping%river%halflife_fall%init(self%deltat)
            call watersheds(i)%pumping%river%halflife_rise%init(self%deltat)
            call watersheds(i)%pumping%gw%halflife_fall%init(self%deltat)
            call watersheds(i)%pumping%gw%halflife_rise%init(self%deltat)
            call watersheds(i)%transfer%halflife%init(self%deltat)
            call watersheds(i)%transfer%overflow%halflife%init(self%deltat, "nomonth")
            call watersheds(i)%snow%init(self%deltat)
            do j = 1, size(watersheds(i)%gw%res)
                call watersheds(i)%gw%res(j)%halflife%init(self%deltat)
                call watersheds(i)%gw%res(j)%overflow%halflife%init(self%deltat)
            enddo
        enddo

        do i = 1, self%ntimestep
            do j = 1, self%watershed_tree%nwatershed
                if (allocated(self%riverpumping%data)) then
                    call watersheds(j)%pumping%river%pumping_budget( &
                        i, self%inputc%riverpumping%data(i, j), &
                        self%riverpumping%data(i, j) &
                    )
                endif
                if (allocated(self%groundwaterpumping%data)) then
                    call watersheds(j)%pumping%gw%pumping_budget( &
                        i, self%inputc%groundwaterpumping%data(i, j), &
                        self%groundwaterpumping%data(i, j) &
                    )
                endif
            enddo
        enddo

        self%area = watersheds%river%area%value
        where(.not. watersheds%river%area%opti) self%area = &
            watersheds%river%area%value  * watersheds%correction%area%value

        end associate
    end subroutine

    subroutine local_riverflow_sum(self, i, j)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: i, j

        integer :: k

        associate( &
            oc => self%outputc, &
            bas => self%watershed_tree%watersheds(j) &
        )

        self%flow_local(i) = oc%runoff%data(i, j)

        if ((trim(bas%transfer%overflow%loss) /= "loss") .and. &
            (trim(bas%transfer%overflow%loss) /= "groundwater")) then
            self%flow_local(i) = self%flow_local(i) + oc%runoff_overflow%data(i, j)
        endif

        do k = 1, size(oc%baseflow)
            self%flow_local(i) = self%flow_local(i) + oc%baseflow(k)%data(i,j)
            self%flow_local(i) = self%flow_local(i) + oc%gw_overflow(k)%data(i,j)
            self%flow_local(i) = self%flow_local(i) + oc%exchanges_flow(k)%data(i,j)
        enddo

        end associate
    end subroutine

    subroutine local_run_standard(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas
        
        integer :: i

        self%flow_local = 0.0

        associate( &
            watersheds => self%watershed_tree%watersheds, &
            oc => self%outputc &
        )

        do i = 1, iend
            if (i >= istart) then
                call self%production_function(i, ibas)
                call self%transfer_function(i, ibas)
            endif
            call self%convert_to_model_obs(i, ibas)
        enddo

        end associate
    end subroutine

    subroutine convert_to_model_obs(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        associate( &
            watersheds => self%watershed_tree%watersheds, &
            oc => self%outputc &
        )

        call self%local_riverflow_sum(istep, ibas) ! mm
        oc%riverflow_local%data(istep, ibas) = &
            watersheds(ibas)%river%concentration%delayed_flow(self%flow_local, istep)
        call self%riverflow_sum(istep, ibas) ! Intantaneous m3/s
        oc%riverflow%data(istep, ibas) = oc%riverflow%data(istep, ibas) + &
            sum(self%delayed_data(istep, ibas))
        call self%watertable_simulation(istep, ibas)

        end associate
    end subroutine

    subroutine run(self, init_states, istart, iend)
        class(simulation), intent(inout) :: self
        type(states_collection), intent(in) :: init_states
        integer, intent(in) :: istart
        integer, intent(in) :: iend

        integer :: i, j
        logical, allocatable :: mask(:)
        logical, allocatable :: done(:)

        associate(watersheds => self%watershed_tree%watersheds)

        allocate(mask(self%watershed_tree%nwatershed))
        mask = .false.

        allocate(done(self%watershed_tree%nwatershed))
        done = .false.

        ! Initialisation of states
        call self%watershed_tree%set_states(init_states)

        ! Initialization and corrections of inputs
        call self%input_correction()

        ! Strahler loop
        do i = 1, maxval(watersheds%strahler_order)
            mask = .false.
            where(watersheds%strahler_order == i) mask = .true.
            ! Watershed loop for a strahler order value
            do while (any(mask))
                do j = 1, self%watershed_tree%nwatershed
                    ! Local run
                    if (mask(j)) then
                        ! Temporal loop
                        if (watersheds(j)%is_source) then
                            call self%local_run(istart, iend, j)
                            mask(j) = .false.
                            done(j) = .true.
                        else if (all(done(watersheds(j)%iupstream))) then
                            call self%local_run(istart, iend, j)
                            mask(j) = .false.
                            done(j) = .true.
                        endif
                    endif
                enddo
            enddo
        enddo

        end associate
    end subroutine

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

        real :: aet_snow
        real :: soil_melt_snow
        real :: melt_snow
        real :: upet_snow
        real :: runoff_snow

        real :: temp
        real :: snow
        real :: rainfall
        real :: pet

        aet_thorn = 0.
        aet_edij = 0.
        aet_snow = 0.
        rain_soil = 0.
        pet_soil = 0.
        runoff_soil = 0.
        upet_soil = 0.

        associate( &
            watersheds => self%watershed_tree%watersheds, &
            thmax => self%watershed_tree%watersheds(ibas)%thornthwaite%capacity%value, &
            edmax => self%watershed_tree%watersheds(ibas)%edijatno%capacity%value, &
            oc => self%outputc &
        )

        rainfall = self%inputc%rainfall%data(istep, ibas) * &
            (1 + watersheds(ibas)%correction%rainfall%value / 100.)
        pet = self%inputc%pet%data(istep, ibas) * &
            (1 + watersheds(ibas)%correction%pet%value / 100.)

        if (allocated(self%inputc%temperature%data)) then
            temp = self%inputc%temperature%data(istep, ibas) + &
                        watersheds(ibas)%snow%correction%temperature%value
            
            if (temp < self%t_min) then
                self%t_min = temp
            endif

            if (allocated(self%inputc%snow%data)) then
                snow =  self%inputc%snow%data(istep, ibas)
            else
                if (temp < 0.0) then
                    snow = rainfall
                    rainfall = 0.0
                else
                    snow = 0.0
                endif
            endif
            print*, "correction", watersheds(ibas)%snow%correction%temperature%value
            print*, "temp", temp
            print*, "snow", snow
            print*, "rainfall", rainfall

            call watersheds(ibas)%snow%production(istep, &
                rainfall, pet, &
                snow, temp, &
                soil_melt_snow, melt_snow, runoff_snow, &
                aet_snow, upet_snow &
            )
            pet_soil = upet_snow
            rain_soil = rainfall
            if (watersheds(ibas)%snow%h > 0) then
                rain_soil = soil_melt_snow
            else
                rain_soil = soil_melt_snow + rainfall
            endif
        else
            runoff_snow = 0
            melt_snow = 0
            pet_soil = pet
            rain_soil = rainfall
        endif

        if (thmax > 0) then
            call watersheds(ibas)%thornthwaite%production( &
                rain_soil, pet_soil, runoff_soil, aet_thorn, upet_soil &
            )
        endif
        if (edmax > 0) then
            if (thmax > 0) then
                rain_soil = runoff_soil
                pet_soil = upet_soil
            endif
            call watersheds(ibas)%edijatno%production( &
                rain_soil, pet_soil, runoff_soil, aet_edij, upet_soil &
            )
        endif
        if ((thmax == 0) .and. (edmax == 0)) then
            call watersheds(ibas)%thornthwaite%production( &
                rain_soil, pet_soil, runoff_soil, aet_thorn, upet_soil &
            )
        endif

        oc%rainfall%data(istep, ibas) = rainfall
        oc%snow%data(istep, ibas) = snow
        oc%pet%data(istep, ibas) = pet
        oc%upet%data(istep, ibas) =  upet_soil
        oc%aet%data(istep, ibas) = aet_thorn + aet_edij + aet_snow
        oc%total_runoff%data(istep, ibas) = runoff_soil + melt_snow + runoff_snow
        oc%h_snow%data(istep, ibas) = watersheds(ibas)%snow%h
        oc%r_snow%data(istep, ibas) = watersheds(ibas)%snow%r
        oc%h_thorn%data(istep, ibas) = watersheds(ibas)%thornthwaite%sw
        oc%h_prog%data(istep, ibas) = watersheds(ibas)%edijatno%sw

        end associate

    end subroutine 

    subroutine transfer_function(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        real :: seepage_gw
        real :: flow
        integer :: i

        associate(bas => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc)

        if (bas%transfer%runoffseepage%value > 0) then
            call bas%transfer%transf( &
                istep, oc%total_runoff%data(istep, ibas), &
                oc%runoff%data(istep, ibas), oc%seepage%data(istep, ibas), &
                oc%runoff_overflow%data(istep, ibas) &
            )
            seepage_gw = oc%seepage%data(istep, ibas)
            if (trim(bas%transfer%overflow%loss) == "groundwater") then
                seepage_gw = seepage_gw + oc%runoff_overflow%data(istep, ibas)
            endif
            do i = 1, size(bas%gw%res)
                call bas%gw%res(i)%drain( &
                    istep, seepage_gw, flow, &
                    oc%gw_overflow(i)%data(istep, ibas), &
                    oc%gw_state(i)%data(istep, ibas) &
                )
                call bas%gw%res(i)%get_baseflow(flow, oc%baseflow(i)%data(istep, ibas))
                call bas%gw%res(i)%get_drainage(flow, oc%drainage(i)%data(istep, ibas))
                call bas%gw%res(i)%ext_drain( &
                    oc%baseflow(i)%data(istep, ibas), &
                    oc%exchanges_flow(i)%data(istep, ibas) &
                )
                seepage_gw = oc%drainage(i)%data(istep, ibas)
                oc%gw_state(i)%data(istep, ibas) = bas%gw%res(i)%h 
            enddo
        else
            oc%runoff%data(istep, ibas) = oc%total_runoff%data(istep, ibas)
            oc%runoff_overflow%data(istep, ibas) = 0.
            oc%seepage%data(istep, ibas) = 0.
            do i = 1, self%watershed_tree%ngw_reservoir
                oc%baseflow(i)%data(istep, ibas) = 0.
                oc%exchanges_flow(i)%data(istep, ibas) = 0.
                oc%gw_state(i)%data(istep, ibas) = 0.
                oc%gw_overflow(i)%data(istep, ibas) = 0.
                oc%gw_state(i)%data(istep, ibas) = 0.
            enddo
        endif

        oc%h_soil%data(istep, ibas) = bas%transfer%h

        end associate
    end subroutine

    subroutine riverflow_sum(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            flow => self%outputc%riverflow%data(istep, ibas), &
            dt => self%deltat(istep), &
            oc => self%outputc &
        )

        flow = self%area(ibas) * 1e+3 * oc%riverflow_local%data(istep, ibas) / dt! mm/dt => m3/s and km2 => m2
        if (allocated(self%riverpumping%data)) then
            flow = flow + &
                watershed%pumping%river%coefficient%value * self%riverpumping%data(istep, ibas)
        endif
        if (flow < watershed%river%minimum_riverflow%value) then
            flow = watershed%river%minimum_riverflow%value
        endif

        end associate
    end subroutine

    subroutine watertable_simulation(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        associate( &
            oc => self%outputc, &
            watershed => self%watershed_tree%watersheds(ibas), &
            nres => self%watershed_tree%watersheds(ibas)%gw%observed_reservoir &
        )

        if (self%watershed_tree%ngw_reservoir > 0) then
            oc%watertable%data(istep, ibas) = watershed%gw%base_level%value + &
                oc%gw_state(nres)%data(istep, ibas) * 0.1 & ! mm to m
                / watershed%gw%storage%coefficient%value
        else
            return
        endif
        
        if (allocated(self%groundwaterpumping%data)) then
            oc%watertable%data(istep, ibas) = oc%watertable%data(istep, ibas) + &
                watershed%pumping%gw%coefficient%value * self%groundwaterpumping%data(istep, ibas)
        endif

        end associate
    end subroutine 

    function delayed_data(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        integer :: i
        integer :: n
        real, allocatable :: delayed_data(:)

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc &
        )

        n = size(watershed%iupstream)
        allocate(delayed_data(n))

        do i = 1, n
            delayed_data(i) = watershed%river%propagation%delayed_flow( &
                oc%riverflow%data(:, watershed%iupstream(i)), istep &
            )
        enddo

        end associate
    end function 

    subroutine set_metrics(self)
        class(simulation), intent(inout) :: self

        call self%compute_metrics( &
            self%outputc%metrics_river, self%outputc%metrics_gw, &
            self%sim_opts%istarting_date, self%ntimestep &
        )
    end subroutine 
    
    subroutine compute_metrics(self, metrics_river, metrics_gw, istart, iend, lopti)
        class(simulation), intent(inout) :: self
        type(metrics_riverflow), intent(out) :: metrics_river(:)
        type(metrics_groundwater), intent(out) :: metrics_gw(:)
        integer, intent(in), optional :: istart
        integer, intent(in), optional :: iend
        logical, intent(in), optional :: lopti

        integer :: jstart, jend
        logical :: mopti
        type(input) :: localobs
        type(input) :: sqrt_riverobs
        type(output) :: sqrt_riverflow
        type(input) :: log_riverobs
        type(output) :: log_riverflow

        jstart = 1
        if (present(istart)) jstart = istart

        mopti = .false.
        if (present(lopti)) mopti = lopti

        associate( oc => self%outputc, &
            ic => self%inputc)

        if (allocated(ic%riverobs%data)) then
            localobs = ic%riverobs

            call self%mask_localobs(mopti, localobs, "riv")

            jend = size(ic%riverobs%data, dim=1)
            if (present(iend)) jend = iend
            metrics_river%nse = nse( &
                localobs%data(jstart:jend, :), &
                oc%riverflow%data(jstart:jend, :), &
                localobs%nodata &
            )
            metrics_river%kge = kge( &
                localobs%data(jstart:jend, :), &
                oc%riverflow%data(jstart:jend, :), &
                localobs%nodata &
            )
            metrics_river%kge_2012 = kge_2012( &
                localobs%data(jstart:jend, :), &
                oc%riverflow%data(jstart:jend, :), &
                localobs%nodata &
            )
            metrics_river%ratio = ratio( &
                localobs%data(jstart:jend, :), &
                oc%riverflow%data(jstart:jend, :), &
                localobs%nodata &
            )
            sqrt_riverobs = localobs
            call sqrt_riverobs%transform("square root")
            sqrt_riverflow = oc%riverflow
            call sqrt_riverflow%transform("square root")
            metrics_river%nse_sqrt = nse( &
                sqrt_riverobs%data(jstart:jend, :), &
                sqrt_riverflow%data(jstart:jend, :), &
                sqrt_riverobs%nodata &
            )
            metrics_river%kge_sqrt = kge( &
                sqrt_riverobs%data(jstart:jend, :), &
                sqrt_riverflow%data(jstart:jend, :), &
                sqrt_riverobs%nodata &
            )
            metrics_river%kge_2012_sqrt = kge_2012( &
                sqrt_riverobs%data(jstart:jend, :), &
                sqrt_riverflow%data(jstart:jend, :), &
                sqrt_riverobs%nodata &
            )
            log_riverobs = localobs
            call log_riverobs%transform("log")
            log_riverflow = oc%riverflow
            call log_riverflow%transform("log")
            metrics_river%nse_log = nse( &
                log_riverobs%data(jstart:jend, :), &
                log_riverflow%data(jstart:jend, :), &
                log_riverobs%nodata &
            )
            metrics_river%kge_log = kge( &
                log_riverobs%data(jstart:jend, :), &
                log_riverflow%data(jstart:jend, :), &
                log_riverobs%nodata &
            )
            metrics_river%kge_2012_log = kge_2012( &
                log_riverobs%data(jstart:jend, :), &
                log_riverflow%data(jstart:jend, :), &
                log_riverobs%nodata &
            )
        else
            metrics_river%nse = 1e+20
            metrics_river%kge = 1e+20
            metrics_river%kge_2012 = 1e+20
            metrics_river%nse_sqrt = 1e+20
            metrics_river%kge_sqrt = 1e+20
            metrics_river%kge_2012_sqrt = 1e+20
            metrics_river%nse_log = 1e+20
            metrics_river%kge_log = 1e+20
            metrics_river%kge_2012_log = 1e+20
        endif

        if (allocated(self%inputc%groundwaterobs%data)) then
            localobs = ic%groundwaterobs

            call self%mask_localobs(mopti, localobs, "gw ")

            jend = size(self%inputc%groundwaterobs%data, dim=1)
            if (present(iend)) jend = iend
            metrics_gw%nse = nse( &
                localobs%data(jstart:jend, :), &
                oc%watertable%data(jstart:jend, :), &
                localobs%nodata &
            )
        else
            metrics_gw%nse = 1e+20
        endif
        
        end associate
    end subroutine

    subroutine mask_localobs(self, lopti, localobs, switch)
        class(simulation), intent(inout) :: self
        type(input), intent(inout) :: localobs
        logical, intent(in) :: lopti
        character(len=3), intent(in) :: switch

        integer :: i
        real :: weight
        
        if (lopti) then
            do i = 1, self%watershed_tree%nwatershed
                if (switch == "gw ") then
                    weight = self%watershed_tree%watersheds(i)%gw%weight
                else 
                    weight = self%watershed_tree%watersheds(i)%river%weight
                endif
                if (weight == 0) then
                    localobs%data(:, i) = localobs%nodata
                endif
            enddo
        endif
    end subroutine

    subroutine set_final_states(self)
        class(simulation), intent(inout) :: self

        call self%watershed_tree%get_states( &
            self%outputc%final_states &
        )
    end subroutine
end module mod_simulation
