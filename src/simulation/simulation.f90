! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
module mod_simulation
    use tomlf_error, only : toml_error, make_error
    use mod_input
    use mod_tree
    use mod_output_collection
    use mod_input_collection
    use mod_metrics
    use mod_states_collection
    use mod_spinup_settings
    use mod_my_date
    use mod_simulation_settings
    use mod_output_settings
    use mod_io, only: create_directory

    use mod_optimization_settings
    use mod_forecast_settings

    use mod_toml_utils, only: to_toml

    implicit none

    type :: simulation
        type(simulation_settings) :: sim_opts
        type(input_collection) :: inputc
        type(output_collection) :: outputc
        type(states_collection) :: init_states
        type(tree) :: watershed_tree
        type(output_settings) :: output_opts
        integer :: ntimestep
        integer :: deltat
        real, allocatable :: flow_local(:, :)
        real, allocatable :: flow(:, :)
        logical, allocatable :: mask(:)
        logical, allocatable :: done(:)
        integer :: iend
        type(toml_error), allocatable :: error
        procedure(abstract_local_run), pointer :: local_run
    contains
        procedure :: init_simulation
        procedure :: init_parameters
        procedure :: allocate_flows
        procedure :: convert_to_model_obs
        procedure, private :: limit_observations
        procedure :: apply_spinup
        procedure :: local_riverflow_sum
        procedure :: super_run
        procedure :: run_strahler
        procedure :: production_function 
        procedure :: transfer_function
        procedure :: riverflow_sum
        procedure :: watertable_simulation
        procedure :: delayed_upstream
        procedure :: set_metrics
        procedure :: compute_metrics
        procedure, private :: mask_localobs
        procedure :: get_states
        procedure :: set_states
        procedure :: set_final_states
        procedure :: check_size_states_collection
        procedure :: write_simulation_outputs
        procedure :: write_outputs => write_simulation_outputs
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

    subroutine init_simulation( &
        self, &
        sim_opts, &
        inputc, &
        init_states, &
        watershed_tree, &
        output_opts, &
        error &
    )
        class(simulation), intent(inout) :: self
        type(input_collection), intent(in) :: inputc
        type(states_collection), intent(in) :: init_states
        type(simulation_settings), intent(in) :: sim_opts
        type(tree), intent(in) :: watershed_tree
        type(output_settings), intent(in) :: output_opts
        type(toml_error), allocatable, intent(out) :: error

        integer :: i

        self%sim_opts = sim_opts
        self%inputc = inputc
        self%watershed_tree = watershed_tree
        self%output_opts = output_opts

        ! Init Tree
        call self%watershed_tree%set_strahler_order() ! Needed if watersheds changes in Tree
        call self%watershed_tree%set_default_meteo() ! Needed if watersheds.iwatershed changes in Tree
        call self%watershed_tree%set_nconfl() ! Needed if is_confluence changes in Tree

        ! Init input collection
        call self%inputc%apply_meteo_weights(self%watershed_tree, error)
        if (allocated(error)) return
        call self%inputc%set_deltat(error)
        if (allocated(error)) return
        call self%inputc%adjust_observation_size()

        ! Allocate influences
        if (allocated(self%inputc%gwinfluence)) then
            do i = 1, self%watershed_tree%nwatershed
                associate(inf => self%watershed_tree%watersheds(i)%influences)
                    call inf%init(size(self%inputc%gwinfluence))
                end associate
            enddo
        else
            do i = 1, self%watershed_tree%nwatershed
                associate(inf => self%watershed_tree%watersheds(i)%influences)
                    if (allocated(inf%gwi)) deallocate(inf%gwi)
                end associate
            enddo
        endif

        ! If any, frame the observation values
        call self%limit_observations()

        ! Init output collection
        call self%outputc%init( &
            self%inputc%rainfall%ntimestep, &
            self%inputc%rainfall%dates%date, &
            self%watershed_tree &
        )

        ! Init simulation settings
        call self%sim_opts%config_simulation_settings( &
            self%inputc%rainfall%dates%date_sec, error &
        )
        if (allocated(error)) return

        ! Define time step data according to input collection
        self%ntimestep = self%inputc%rainfall%ntimestep
        self%deltat = self%inputc%deltat

        ! Define array used for strahler computation
        if (allocated(self%mask)) deallocate(self%mask)
        allocate(self%mask(self%watershed_tree%nwatershed))
        self%mask = .false.
        
        if (allocated(self%done)) deallocate(self%done)
        allocate(self%done(self%watershed_tree%nwatershed))
        self%done = .false.

        ! Initialisation of parameters
        call self%init_parameters()

        ! Init initial states
        call self%init_states%allocate_states( &
            self%watershed_tree%nwatershed, self%watershed_tree%tsizes &
        )
        call self%check_size_states_collection(error)
        if (allocated(error)) return
        call self%init_states%set_from_another_states(init_states)
    end subroutine 
    
    subroutine allocate_flows(self, flow, nmax)
        class(simulation), intent(inout) :: self
        real, allocatable, intent(inout) :: flow(:, :)
        integer, intent(in) :: nmax

        real, allocatable :: tmp(:, :)
        integer :: istart

        if (allocated(flow)) then
            allocate(tmp, source=flow)
            tmp = flow
            deallocate(flow)
            allocate(flow( &
                -nmax:self%ntimestep, &
                self%watershed_tree%nwatershed &
            ))
            flow = 0.0
            istart = max(lbound(tmp, 1), lbound(flow, 1))
            flow(istart:, :) = tmp(istart:, :)
            deallocate(tmp)
        else
            allocate(flow( &
                -nmax:self%ntimestep, &
                self%watershed_tree%nwatershed &
            ))
            flow = 0.0
        endif
    end subroutine 

    subroutine super_run(self, istart, iend)
        class(simulation), intent(inout) :: self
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

        self%local_run => local_run_standard
        call self%apply_spinup(self%init_states, init_spinup_states)
        call self%set_states(init_spinup_states, kstart - 1)
        call self%run_strahler(kstart, kend)
    end subroutine 

    subroutine apply_spinup(self, init_states, init_spinup_states)
        class(simulation), intent(inout) :: self
        type(states_collection), intent(in) :: init_states
        type(states_collection), intent(out) :: init_spinup_states

        integer :: i

        associate(s => self%sim_opts%spinup_opts)

        init_spinup_states = init_states
        if (s%cycles > 0) then
            do i = 1, s%cycles
                call self%set_states(init_spinup_states, s%istarting_date - 1)
                call self%run_strahler(s%istarting_date, s%iending_date)
                call self%get_states(init_spinup_states, s%iending_date)
            enddo
        endif

        end associate
    end subroutine

    subroutine init_parameters(self, init_area)
        class(simulation), intent(inout) :: self
        logical, optional, intent(in) :: init_area

        logical :: init_area2

        init_area2 = .true.
        if (present(init_area)) init_area2 = init_area

        ! Init all watershed parameters
        call self%watershed_tree%init_tree_parameters(self%deltat, init_area2)

        ! (Re)init max sizes flow_local, flow, gw reservoir, and influences
        call self%watershed_tree%set_max_array_sizes()

        ! Allocate flow_local and flow and init to zeros
        call self%allocate_flows(self%flow_local, &
            self%watershed_tree%tsizes%nmax_conc)
        call self%allocate_flows(self%flow, &
            self%watershed_tree%tsizes%nmax_prop)
        
    end subroutine

    subroutine limit_observations(self)
        class(simulation), intent(inout) :: self

        integer :: i 

        if (allocated(self%inputc%riverobs%data)) then
            associate(obs => self%inputc%riverobs%data)
            do i = 1, self%watershed_tree%nwatershed
                if (allocated(self%watershed_tree%watersheds(i)%river%obslim)) then
                    associate (ol => self%watershed_tree%watersheds(i)%river%obslim)
                    if (ol(2) - ol(1) >= 1e-6) then
                        where(obs(:, i) /= self%inputc%riverobs%nodata)
                            where(obs(:, i) < ol(1)) obs(:, i) = self%inputc%riverobs%nodata
                            where(obs(:, i) > ol(2)) obs(:, i) = self%inputc%riverobs%nodata
                        end where
                    endif
                    end associate
                endif
            enddo
            end associate
        endif

        if (allocated(self%inputc%groundwaterobs%data)) then
            associate(obs => self%inputc%groundwaterobs%data)
            do i = 1, self%watershed_tree%nwatershed
                if (allocated(self%watershed_tree%watersheds(i)%gw%obslim)) then
                    associate(ol => self%watershed_tree%watersheds(i)%gw%obslim)
                    if (ol(2) - ol(1) >= 1e-6) then
                        where(obs(:, i) /= self%inputc%groundwaterobs%nodata)
                            where(obs(:, i) < ol(1)) obs(:, i) = self%inputc%groundwaterobs%nodata
                            where(obs(:, i) > ol(2)) obs(:, i) = self%inputc%groundwaterobs%nodata
                        end where
                    endif
                    end associate
                endif
            enddo
            end associate
        endif
    end subroutine


    subroutine local_riverflow_sum(self, i, j, flow)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: i, j
        real, intent(out) :: flow

        integer :: k

        associate( &
            oc => self%outputc, &
            bas => self%watershed_tree%watersheds(j) &
        )

        flow = oc%runoff%data(i, j)

        if ((trim(bas%transfer%overflow%loss) /= "loss") .and. &
            (trim(bas%transfer%overflow%loss) /= "groundwater")) then
            flow = flow + oc%runoff_overflow%data(i, j)
        endif

        do k = 1, size(oc%baseflow)
            flow = flow + oc%baseflow(k)%data(i,j)
            flow = flow + oc%gw_overflow(k)%data(i,j)
            flow = flow + oc%exchanges_flow(k)%data(i,j)
        enddo

        end associate
    end subroutine

    subroutine local_run_standard(self, istart, iend, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istart
        integer, intent(in) :: iend
        integer, intent(in) :: ibas
        
        integer :: i
        
        associate( &
            watersheds => self%watershed_tree%watersheds, &
            oc => self%outputc &
        )

        do i = istart, iend
            if (.not. watersheds(ibas)%is_confluence) then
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
        
        real :: flow_loc
        real :: flow_out

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc, &
            nconc => self%watershed_tree%tsizes%nmax_conc &
        )

        ! Update current time step
        call self%local_riverflow_sum(istep, ibas, &
            self%flow_local(istep, ibas)) ! No pumping

        ! Delay
        flow_loc = watershed%river%concentration%delayed_flow( &
                self%flow_local(:, ibas), istep, nconc)
        oc%riverflow_local%data(istep, ibas) = flow_loc

        ! Update outlet riverflow
        if (watershed%is_confluence) then
            ! No delay
            flow_out = sum(self%flow(istep, watershed%iupstream))
        else
            flow_loc = watershed%river%area_corr * 1e+3 * flow_loc / self%deltat! mm/dt => m3/s and km2 => m2
            flow_out = flow_loc + sum(self%delayed_upstream(istep, ibas))
        endif

        call self%riverflow_sum(istep, ibas, flow_out) ! Pumping + minimum riverflow
        self%flow(istep, ibas) = flow_out 
        oc%riverflow%data(istep, ibas) = flow_out

        call self%watertable_simulation(istep, ibas)

        end associate
    end subroutine

    subroutine run_strahler(self, kstart, kend)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: kstart, kend

        integer :: i, j

        associate(watersheds => self%watershed_tree%watersheds)

        self%done = .false.

        do i = 1, maxval(watersheds%strahler_order)
            self%mask = .false.
            where(watersheds%strahler_order == i) self%mask = .true.
            ! Watershed loop for a strahler order value
            do while (any(self%mask))
                do j = 1, self%watershed_tree%nwatershed
                    ! Local run
                    if (self%mask(j)) then
                        ! Temporal loop
                        if (watersheds(j)%is_source) then
                            call self%local_run(kstart, kend, j)
                            self%mask(j) = .false.
                            self%done(j) = .true.
                        else if (all(self%done(watersheds(j)%iupstream))) then
                            call self%local_run(kstart, kend, j)
                            self%mask(j) = .false.
                            self%done(j) = .true.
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

        rain_soil = 0.
        pet_soil = 0.
        runoff_soil = 0.
        upet_soil = 0.

        aet_snow = 0.
        soil_melt_snow = 0.
        melt_snow = 0.
        upet_snow = 0.
        runoff_snow = 0.

        associate( &
            watersheds => self%watershed_tree%watersheds, &
            thmax => self%watershed_tree%watersheds(ibas)%thornthwaite%capacity%value, &
            edmax => self%watershed_tree%watersheds(ibas)%edijatno%capacity%value, &
            oc => self%outputc &
        )

        rainfall = self%inputc%rainfall%data(istep, ibas) * &
            (1 + watersheds(ibas)%correction%rainfall%value * 0.01)
        pet = self%inputc%pet%data(istep, ibas) * &
            (1 + watersheds(ibas)%correction%pet%value * 0.01)
        temp = 0.
        snow = 1e20

        if (allocated(self%inputc%temperature%data)) then
            temp = self%inputc%temperature%data(istep, ibas)
            
            if (allocated(self%inputc%snow%data)) then
                snow =  self%inputc%snow%data(istep, ibas)
            endif

            call watersheds(ibas)%snow%production( &
                rainfall, pet, &
                snow, temp, &
                soil_melt_snow, melt_snow, runoff_snow, &
                aet_snow, upet_snow &
            )
            pet_soil = upet_snow
            if (watersheds(ibas)%snow%h > 0.0) then
                rain_soil = soil_melt_snow
            else
                rain_soil = soil_melt_snow + rainfall
            endif
        else
            snow = 0.0
            runoff_snow = 0.0
            melt_snow = 0.0
            pet_soil = pet
            rain_soil = rainfall
        endif

        if (thmax > 0.0) then
            call watersheds(ibas)%thornthwaite%production( &
                rain_soil, pet_soil, runoff_soil, aet_thorn, upet_soil &
            )
        endif
        if (edmax > 0.0) then
            if (thmax > 0.0) then
                rain_soil = runoff_soil
                pet_soil = upet_soil
            endif
            call watersheds(ibas)%edijatno%production( &
                rain_soil, pet_soil, runoff_soil, aet_edij, upet_soil &
            )
        endif
        if ((thmax == 0.0) .and. (edmax == 0.0)) then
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
        real :: pump_gw
        real :: pump_gw_unmet
        real :: flow
        integer :: i

        pump_gw_unmet = 0.

        associate(bas => self%watershed_tree%watersheds(ibas), &
            oc => self%outputc)

        if (bas%transfer%runoffseepage%value > 0) then
            call bas%transfer%transf( &
                oc%total_runoff%data(istep, ibas), &
                oc%runoff%data(istep, ibas), oc%seepage%data(istep, ibas), &
                oc%runoff_overflow%data(istep, ibas) &
            )
            seepage_gw = oc%seepage%data(istep, ibas)
            if (trim(bas%transfer%overflow%loss) == "groundwater") then
                seepage_gw = seepage_gw + oc%runoff_overflow%data(istep, ibas)
            endif
            do i = 1, size(bas%gw%res)
                pump_gw = 0.0
                if (bas%gw%direct_pumping .and. (i == bas%gw%observed_reservoir)) then
                    if (allocated(self%inputc%groundwaterpumping%data)) then
                        pump_gw = self%inputc%groundwaterpumping%data(istep, ibas) * 1e-3 * self%deltat &
                            / bas%river%area_corr
                    endif
                endif
                seepage_gw = seepage_gw + pump_gw
                call bas%gw%res(i)%drain( &
                    seepage_gw, flow, &
                    oc%gw_overflow(i)%data(istep, ibas), &
                    oc%gw_state(i)%data(istep, ibas), &
                    pump_gw_unmet &
                )
                call bas%gw%res(i)%get_baseflow(flow, oc%baseflow(i)%data(istep, ibas))
                call bas%gw%res(i)%get_drainage(flow, oc%drainage(i)%data(istep, ibas))
                call bas%gw%res(i)%ext_drain( &
                    oc%baseflow(i)%data(istep, ibas), &
                    oc%exchanges_flow(i)%data(istep, ibas) &
                )
                seepage_gw = oc%drainage(i)%data(istep, ibas)
                oc%gw_state(i)%data(istep, ibas) = bas%gw%res(i)%h 
                if (i == bas%gw%observed_reservoir) then
                    oc%gw_unmet_pump%data(istep, ibas) = pump_gw_unmet
                endif
            enddo
        else
            oc%runoff%data(istep, ibas) = oc%total_runoff%data(istep, ibas)
            oc%runoff_overflow%data(istep, ibas) = 0.
            oc%seepage%data(istep, ibas) = 0.
            do i = 1, self%watershed_tree%tsizes%ngw_reservoir
                oc%baseflow(i)%data(istep, ibas) = 0.
                oc%exchanges_flow(i)%data(istep, ibas) = 0.
                oc%gw_state(i)%data(istep, ibas) = 0.
                oc%gw_overflow(i)%data(istep, ibas) = 0.
            enddo
        endif

        oc%h_soil%data(istep, ibas) = bas%transfer%h

        end associate
    end subroutine

    subroutine riverflow_sum(self, istep, ibas, flow)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas
        real, intent(inout) :: flow

        real :: pump

        associate(watershed => self%watershed_tree%watersheds(ibas))

        flow = watershed%river%exchange_riverflow%value + flow

        if (allocated(self%inputc%riverpumping%data)) then
            call watershed%pumping%river%pumping_budget( &
                self%inputc%riverpumping%data(istep, ibas), pump &
            )
            flow = flow + &
                watershed%pumping%river%coefficient%value * pump
            self%outputc%riverpump_deficit%data(istep, ibas) = 0.0
        endif

        if (flow < 0.0) then
            self%outputc%riverpump_deficit%data(istep, ibas) = - flow
            flow = max(flow, 0.0)
        endif

        end associate
    end subroutine

    subroutine watertable_simulation(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        real :: pump

        integer :: i
        integer :: wat_nres

        associate( &
            oc => self%outputc, &
            watershed => self%watershed_tree%watersheds(ibas), &
            nres => self%watershed_tree%watersheds(ibas)%gw%observed_reservoir &
        )

        wat_nres = size(watershed%gw%res)
        
        if ( &
            (wat_nres > 0) .and. & ! Check if a reservoir exists
            (nres >= 1) .and. & ! Check if the observed reservoir exists
            (nres <= wat_nres) .and. &
            (watershed%gw%storage%coefficient%value > 0.0) &
        ) then
                oc%watertable%data(istep, ibas) = watershed%gw%base_level%value + &
                    oc%gw_state(nres)%data(istep, ibas) * 0.1 & ! mm to m
                    / watershed%gw%storage%coefficient%value
        else
            oc%watertable%data(istep, ibas) = watershed%gw%base_level%value
        endif
        
        if (allocated(self%inputc%groundwaterpumping%data)) then
            call watershed%pumping%gw%pumping_budget( &
                self%inputc%groundwaterpumping%data(istep, ibas), pump &
            )
            oc%watertable%data(istep, ibas) = oc%watertable%data(istep, ibas) + &
                watershed%pumping%gw%coefficient%value * pump
        endif

        if (allocated(self%inputc%gwinfluence)) then
            do i = 1, size(self%inputc%gwinfluence)
                if (allocated(self%inputc%gwinfluence(i)%data)) then
                    call watershed%influences%gwi(i)%pumping_budget( &
                        self%inputc%gwinfluence(i)%data(istep, ibas), pump &
                    )
                    oc%watertable%data(istep, ibas) = oc%watertable%data(istep, ibas) + &
                        watershed%influences%gwi(i)%coefficient%value * pump
                endif
            enddo
        endif

        end associate
    end subroutine 

    function delayed_upstream(self, istep, ibas)
        class(simulation), intent(inout) :: self
        integer, intent(in) :: istep
        integer, intent(in) :: ibas

        integer :: i
        integer :: n
        real, allocatable :: delayed_upstream(:)

        associate( &
            watershed => self%watershed_tree%watersheds(ibas), &
            nprop => self%watershed_tree%tsizes%nmax_prop &
        )

        n = size(watershed%iupstream)
        allocate(delayed_upstream(n))

        do i = 1, n
            delayed_upstream(i) = watershed%river%propagation%delayed_flow( &
                self%flow(:, watershed%iupstream(i)), istep, nprop &
            )
        enddo

        end associate
    end function 

    subroutine set_metrics(self)
        class(simulation), intent(inout) :: self

        call self%compute_metrics( &
            self%outputc%metrics_river, self%outputc%metrics_gw, &
            istart=self%sim_opts%istarting_date, iend=self%ntimestep &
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

            jend = size( &
                ic%riverobs%data(1:self%ntimestep, :), &
                dim=1 &
            )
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

            jend = size( &
                self%inputc%groundwaterobs%data(1:self%ntimestep, :), &
                dim=1 &
            )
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

    subroutine get_states(self, statesc, iend)
        ! Return states collection from simulation
        class(simulation), intent(inout) :: self
        type(states_collection), intent(inout) :: statesc
        integer, intent(in) :: iend

        integer :: i, j
        integer :: istart1, istart2

        associate(w => self%watershed_tree%watersheds)
        
        istart1 = iend - self%watershed_tree%tsizes%nmax_conc + 1
        istart2 = iend - self%watershed_tree%tsizes%nmax_prop + 1

        statesc%states%h_snow = w%snow%h
        statesc%states%r_snow = w%snow%r
        statesc%states%h_thornthwaite = w%thornthwaite%sw
        statesc%states%h_edijatno = w%edijatno%sw
        statesc%states%h_transfer = w%transfer%h
        statesc%states%h_pump_riv = w%pumping%river%h
        statesc%states%h_pump_gw = w%pumping%gw%h
        statesc%states%gm_pump_riv = w%pumping%river%gm
        statesc%states%gm_pump_gw = w%pumping%gw%gm
        do i=1, self%watershed_tree%nwatershed
            do j=1, size(w(i)%gw%res)
                statesc%states(i)%h_groundwater(j) = &
                    w(i)%gw%res(j)%h
            enddo
            if (allocated(w(i)%influences%gwi)) then
                do j=1, size(w(i)%influences%gwi)
                    statesc%states(i)%h_infl_gw(j) = &
                        w(i)%influences%gwi(j)%h
                    statesc%states(i)%gm_infl_gw(j) = &
                        w(i)%influences%gwi(j)%gm
                enddo
            endif
            statesc%states(i)%q_local = self%flow_local(istart1:iend, i)
            statesc%states(i)%q_outlet = self%flow(istart2:iend, i)
        enddo

        end associate
    end subroutine

    subroutine set_states(self, statesc, iend, only_levels)
        ! Set states collection to simulation
        class(simulation), intent(inout) :: self
        type(states_collection), intent(in) :: statesc
        integer, intent(in) :: iend
        logical, optional :: only_levels

        integer :: i, j
        integer :: istart1, istart2
        logical :: update_flow

        update_flow = .true.
        if (present(only_levels)) update_flow = .not. only_levels

        associate(w => self%watershed_tree%watersheds)

        istart1 = iend - self%watershed_tree%tsizes%nmax_conc + 1
        istart2 = iend - self%watershed_tree%tsizes%nmax_prop + 1

        w%snow%h = statesc%states%h_snow
        w%snow%r = statesc%states%r_snow
        w%thornthwaite%sw = statesc%states%h_thornthwaite
        w%edijatno%sw = statesc%states%h_edijatno
        w%transfer%h = statesc%states%h_transfer
        w%pumping%river%h = statesc%states%h_pump_riv
        w%pumping%river%gm = statesc%states%gm_pump_riv
        w%pumping%gw%h = statesc%states%h_pump_gw
        w%pumping%gw%gm = statesc%states%gm_pump_gw
        do i=1, self%watershed_tree%nwatershed
            do j=1, size(w(i)%gw%res)
                w(i)%gw%res(j)%h = &
                    statesc%states(i)%h_groundwater(j)
            enddo
            if (allocated(w(i)%influences%gwi)) then
                do j=1, size(w(i)%influences%gwi)
                    w(i)%influences%gwi(j)%h = &
                        statesc%states(i)%h_infl_gw(j)
                    w(i)%influences%gwi(j)%gm = &
                        statesc%states(i)%gm_infl_gw(j)
                enddo
            endif
            if (update_flow) then
                self%flow_local(istart1:iend, i) = statesc%states(i)%q_local
                self%flow(istart2:iend, i) = statesc%states(i)%q_outlet
            endif
        enddo

        end associate
    end subroutine

    subroutine set_final_states(self)
        class(simulation), intent(inout) :: self

        call self%get_states( &
            self%outputc%final_states, self%ntimestep &
        )
    end subroutine

    subroutine check_size_states_collection(self, error)
        class(simulation), intent(inout) :: self
        type(toml_error), allocatable, intent(out) :: error

        integer :: i

        if (size(self%init_states%states) /= self%watershed_tree%nwatershed) then
            call make_error( &
                error, &
                "Inconsistent number of watersheds in states." &
            )
            return 
        endif

        do i = 1, self%watershed_tree%nwatershed
            if ( &
                size(self%init_states%states(i)%h_groundwater) /= &
                self%watershed_tree%tsizes%ngw_reservoir &
            ) then
                call make_error( &
                    error, &
                    "Inconsistent number of groundwater reservoirs in model states." &
                )
                return 
            endif
            associate(v => self%init_states%states(i)%h_infl_gw)
                if (allocated(self%init_states%states(i)%h_infl_gw)) then
                    if ((size(v) /= self%watershed_tree%tsizes%nmax_infl)) then
                        call make_error( &
                            error, &
                            "Inconsistent number of influences in model states" &
                        )
                    endif
                endif
            end associate
            associate(v => self%init_states%states(i)%gm_infl_gw)
                if (allocated(self%init_states%states(i)%gm_infl_gw)) then
                    if ((size(v) /= self%watershed_tree%tsizes%nmax_infl)) then
                        call make_error( &
                            error, &
                            "Inconsistent number of influences in model states" &
                        )
                    endif
                endif
            end associate
        enddo
    end subroutine

    subroutine write_simulation_outputs( &
        self, &
        dir, &
        opti_opts, &
        fcast_opts, &
        error, &
        output_opts &
    )
        class(simulation), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(optimization_settings), intent(in) :: opti_opts
        type(forecast_settings), intent(in) :: fcast_opts
        type(toml_error), allocatable, intent(out) :: error
        type(output_settings), intent(in), optional :: output_opts

        character(len=:), allocatable :: name
        character(len=:), allocatable :: dir2

        type(output_settings) :: output_opts2

        if (present(output_opts)) then
            output_opts2 = output_opts
        else
            output_opts2 = self%output_opts
        endif

        name = trim(dir)//'/riverflow.csv'
        call self%outputc%write_riverflow(name, self%watershed_tree)
        name = trim(dir)//'/watertable.csv'
        call self%outputc%write_watertable(name, self%watershed_tree)

        if (output_opts2%states) then
            name = trim(dir)//'/final_states.csv'
            call self%outputc%write_states(name, self%watershed_tree)
        endif

        if (output_opts2%budget) then
            dir2 = trim(dir)//'/budget'
            call create_directory(dir2, error)
            if (allocated(error)) return

            call self%outputc%write_budget(dir2, self%watershed_tree)
        endif

        if (output_opts2%metrics) then
            name = trim(dir)//'/metrics_watertable.csv'
            call write_metrics_watertable( &
                name, self%outputc%metrics_gw, self%watershed_tree &
            )
            name = trim(dir)//'/metrics_riverflow.csv'
            call write_metrics_riverflow( &
                name, self%outputc%metrics_river, self%watershed_tree &
            )
        endif

        if (output_opts2%parameters) then
            name = trim(dir)//'/parameters.csv'
            call write_parameters(name, self%watershed_tree)
        endif

        if (output_opts2%toml) then
            name = trim(dir)//"/parameters.toml"
            call to_toml( &
                name, self%inputc%filenames, &
                self%inputc%fmt, output_opts2, &
                self%sim_opts, opti_opts, &
                fcast_opts, self%watershed_tree, &
                error &
            )
            if (allocated(error)) return
        endif
    end subroutine
end module mod_simulation
