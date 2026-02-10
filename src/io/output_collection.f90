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
module mod_output_collection
    use tomlf_error, only : toml_error

    use datetime_module

    use mod_output
    use mod_tree
    use mod_metrics
    use mod_output_settings
    use mod_states_collection
    use mod_my_date
    use mod_c_interface, only: c_setlocale

    implicit none

    type :: output_collection

        type(output) :: riverflow
        type(output) :: watertable

        type(output) :: rainfall
        type(output) :: snow
        type(output) :: pet
        type(output) :: upet
        type(output) :: aet
        type(output) :: total_runoff
        type(output) :: h_snow
        type(output) :: r_snow
        type(output) :: h_thorn
        type(output) :: h_prog

        type(output) :: runoff
        type(output) :: runoff_overflow
        type(output) :: seepage
        type(output) :: gw_unmet_pump
        type(output) :: h_soil

        type(output) :: riverflow_local
        type(output) :: riverpump_deficit

        type(output), allocatable :: baseflow(:)
        type(output), allocatable :: drainage(:)
        type(output), allocatable :: exchanges_flow(:)
        type(output), allocatable :: gw_overflow(:)
        type(output), allocatable :: gw_state(:)
        type(datetime), allocatable :: dates(:)

        type(metrics_riverflow), allocatable :: metrics_river(:)
        type(metrics_groundwater), allocatable :: metrics_gw(:)
        type(metrics_riverflow), allocatable :: metrics_opti_river(:)
        type(metrics_groundwater), allocatable :: metrics_opti_gw(:)

        type(states_collection) :: final_states
    contains
        procedure :: init => init_output_collection
        procedure :: init_to_zeros
        procedure :: write_output
        procedure :: write_riverflow
        procedure :: write_watertable
        procedure :: write_budget
        procedure :: write_states
    end type output_collection

contains

    subroutine init_output_collection(self, ntimestep, dates, watershed_tree)
        class(output_collection), intent(inout) :: self
        integer, intent(in) :: ntimestep
        type(datetime), intent(in) :: dates(:)
        type(tree), intent(in) :: watershed_tree

        integer :: nwatershed
        integer :: i

        call c_setlocale()

        nwatershed = watershed_tree%nwatershed

        if (allocated(self%dates)) deallocate(self%dates)
        allocate(self%dates(size(dates)))
        self%dates = dates

        call self%rainfall%init(ntimestep, nwatershed)
        call self%snow%init(ntimestep, nwatershed)
        call self%pet%init(ntimestep, nwatershed)
        call self%upet%init(ntimestep, nwatershed)
        call self%aet%init(ntimestep, nwatershed)
        call self%total_runoff%init(ntimestep, nwatershed)
        call self%h_snow%init(ntimestep, nwatershed)
        call self%r_snow%init(ntimestep, nwatershed)
        call self%h_thorn%init(ntimestep, nwatershed)
        call self%h_prog%init(ntimestep, nwatershed)

        call self%runoff%init(ntimestep,nwatershed)
        call self%runoff_overflow%init(ntimestep, nwatershed)
        call self%seepage%init(ntimestep, nwatershed)
        call self%gw_unmet_pump%init(ntimestep, nwatershed)
        call self%h_soil%init(ntimestep, nwatershed)

        call self%riverflow%init(ntimestep, nwatershed)
        call self%riverflow_local%init(ntimestep, nwatershed)
        self%riverflow%nodata = -2.
        call self%riverpump_deficit%init(ntimestep, nwatershed)

        call self%watertable%init(ntimestep, nwatershed)
        self%watertable%nodata = 9999.

        if (allocated(self%gw_state)) deallocate(self%gw_state)
        if (allocated(self%baseflow)) deallocate(self%baseflow)
        if (allocated(self%exchanges_flow)) deallocate(self%exchanges_flow)
        if (allocated(self%drainage)) deallocate(self%drainage)
        if (allocated(self%gw_overflow)) deallocate(self%gw_overflow)
        allocate(self%gw_state(watershed_tree%tsizes%ngw_reservoir))
        allocate(self%baseflow(watershed_tree%tsizes%ngw_reservoir))
        allocate(self%exchanges_flow(watershed_tree%tsizes%ngw_reservoir))
        allocate(self%drainage(watershed_tree%tsizes%ngw_reservoir))
        allocate(self%gw_overflow(watershed_tree%tsizes%ngw_reservoir))
        do i = 1, watershed_tree%tsizes%ngw_reservoir
            call self%gw_state(i)%init(ntimestep, nwatershed)
            call self%baseflow(i)%init(ntimestep, nwatershed)
            call self%exchanges_flow(i)%init(ntimestep, nwatershed)
            call self%drainage(i)%init(ntimestep, nwatershed)
            call self%gw_overflow(i)%init(ntimestep, nwatershed)
        enddo

        if (allocated(self%metrics_gw)) deallocate(self%metrics_gw)
        allocate(self%metrics_gw(nwatershed))

        if (allocated(self%metrics_river)) deallocate(self%metrics_river)
        allocate(self%metrics_river(nwatershed))

        if (allocated(self%metrics_opti_gw)) deallocate(self%metrics_opti_gw)
        allocate(self%metrics_opti_gw(nwatershed))

        if (allocated(self%metrics_opti_river)) deallocate(self%metrics_opti_river)
        allocate(self%metrics_opti_river(nwatershed))

        call self%final_states%allocate_states( &
            nwatershed, watershed_tree%tsizes &
        )
    end subroutine 

    subroutine init_to_zeros(self)
        class(output_collection), intent(inout) :: self

        integer :: i

        self%rainfall%data = 0.0
        self%snow%data = 0.0
        self%pet%data = 0.0
        self%upet%data = 0.0
        self%aet%data = 0.0
        self%total_runoff%data = 0.0
        self%h_snow%data = 0.0
        self%r_snow%data = 0.0
        self%h_thorn%data = 0.0
        self%h_prog%data = 0.0

        self%runoff%data = 0.0
        self%runoff_overflow%data = 0.0
        self%seepage%data = 0.0
        self%gw_unmet_pump%data = 0.0
        self%h_soil%data = 0.0

        self%riverflow%data = 0.0
        self%riverflow_local%data = 0.0
        self%riverpump_deficit%data = 0.0

        self%watertable%data = 0.0
        do i = 1, size(self%gw_state)
            self%gw_state(i)%data = 0.0
            self%baseflow(i)%data = 0.0
            self%exchanges_flow(i)%data = 0.0
            self%drainage(i)%data = 0.0
            self%gw_overflow(i)%data = 0.0
        enddo
    end subroutine

    subroutine write_parameters(name, watershed_tree)
        character(len=*), intent(in) :: name
        type(tree), intent(in) :: watershed_tree

        integer :: i, j
        integer :: iul, ierr
        integer :: n
        integer, parameter :: nconst = 26
        real, allocatable :: record(:)
        character(len=19), allocatable :: header(:)
        character(len=19) :: gw_header(5)
        character(len=19) :: infl_header(3)
        character(len=64) :: fmt

        allocate(header( &
            nconst + 2 + 5 * watershed_tree%tsizes%ngw_reservoir + &
            3 * watershed_tree%tsizes%nmax_infl &
        ))
        allocate(record( &
            nconst + 5 * watershed_tree%tsizes%ngw_reservoir + &
            3 * watershed_tree%tsizes%nmax_infl &
        ))

        record = 0.0

        header(1:nconst+2) = [ &
            "ID                 ", &
            "Name               ", &
            "Rainfall_corr      ", &
            "PET_corr           ", &
            "Area_corr          ", &
            "Concentration_time ", &
            "Propagation_time   ", &
            "Thorn_capacity     ", &
            "Progr_capacity     ", &
            "Transfer_halflife  ", &
            "Transfer_runsee    ", &
            "Overflow_threshold ", &
            "Overflow_halflife  ", &
            "Snow_retention     ", &
            "Snow_soil_melting  ", &
            "Snow_temp_corr     ", &
            "Snow_pet_corr      ", &
            "Snow_rainfall_corr ", &
            "Snow_degreeday_coef", &
            "Snow_degreeday_temp", &
            "Pump_riv_coef      ", &
            "Pump_riv_rise      ", &
            "Pump_riv_fall      ", &
            "Pump_gw_coef       ", &
            "Pump_gw_rise       ", &
            "Pump_gw_fall       ", &
            "Gw_storage         ", &
            "Gw_base_level      " &
        ]

        gw_header = [ &
            "Gw_drainage. ", &
            "Gw_baseflow. ", &
            "Gw_exchanges.", &
            "Gw_threshold.", &
            "Gw_overflow. " &
        ]

        n = nconst + 2
        do i = 1, watershed_tree%tsizes%ngw_reservoir
            do j = 1, size(gw_header)
                n = n + 1
                write(header(n), "(A, I0)") trim(gw_header(j)), i
            enddo
        enddo

        infl_header = [ &
            "Infl_gw_coef.", &
            "Infl_gw_rise.", &
            "Infl_gw_fall." &
        ]

        do i = 1, watershed_tree%tsizes%nmax_infl
            do j = 1, size(infl_header)
                n = n + 1
                write(header(n), "(A, I0)") trim(infl_header(j)), i
            enddo
        enddo

        open(action='write', file=trim(name), iostat=ierr, newunit=iul)

        write(fmt, '("(", I0, "(A19, ", A, "), A19)")') &
            size(header) - 1, '";"'
        write(iul, trim(fmt)) (trim(header(i)), i = 1, size(header))
            
        write(fmt, '("(I19, ", A, ", A19, ", A, ", " I0, "(F19.5, ", A, "), F19.5)")') &
            '";"', '";"', size(record) - 1, '";"'

        associate(bas => watershed_tree%watersheds)
        do i = 1, watershed_tree%nwatershed
            record(1) = bas(i)%correction%rainfall%value
            record(2) = bas(i)%correction%pet%value
            record(3) = bas(i)%correction%area%value
            record(4) = bas(i)%river%concentration%time%value
            record(5) = bas(i)%river%propagation%time%value
            record(6) = bas(i)%thornthwaite%capacity%value
            record(7) = bas(i)%edijatno%capacity%value
            record(8) = bas(i)%transfer%halflife%time%value
            record(9) = bas(i)%transfer%runoffseepage%value
            record(10) = bas(i)%transfer%overflow%threshold%value
            record(11) = bas(i)%transfer%overflow%halflife%time%value
            record(12) = bas(i)%snow%max_retention%value
            record(13) = bas(i)%snow%soil_melting%value
            record(14) = bas(i)%snow%correction%temperature%value
            record(15) = bas(i)%snow%correction%evaporation%value
            record(16) = bas(i)%snow%correction%rainfall_melting%value
            record(17) = bas(i)%snow%degree_day%coefficient%value
            record(18) = bas(i)%snow%degree_day%temperature%value
            record(19) = bas(i)%pumping%river%coefficient%value
            record(20) = bas(i)%pumping%river%halflife_rise%time%value
            record(21) = bas(i)%pumping%river%halflife_fall%time%value
            record(22) = bas(i)%pumping%gw%coefficient%value
            record(23) = bas(i)%pumping%gw%halflife_rise%time%value
            record(24) = bas(i)%pumping%gw%halflife_fall%time%value
            record(25) = bas(i)%gw%storage%coefficient%value
            record(26) = bas(i)%gw%base_level%value
            n = nconst
            do j = 1, watershed_tree%tsizes%ngw_reservoir
                if (j <= size(bas(i)%gw%res)) then
                    n = n + 1
                    record(n) = bas(i)%gw%res(j)%halflife%tdrain%value
                    n = n + 1
                    record(n) = bas(i)%gw%res(j)%halflife%tbaseflow%value
                    n = n + 1
                    record(n) = bas(i)%gw%res(j)%exchanges%value
                    n = n + 1
                    record(n) = bas(i)%gw%res(j)%overflow%halflife%time%value
                    n = n + 1
                    record(n) = bas(i)%gw%res(j)%overflow%threshold%value
                else
                    n = n + 5
                endif
            enddo
            do j = 1, watershed_tree%tsizes%nmax_infl
                ! If nmax_infl > 0, gwi always allocated => see tree%set_max_array_sizes
                if (j <= size(bas(i)%influences%gwi)) then
                    n = n + 1
                    record(n) = bas(i)%influences%gwi(j)%coefficient%value
                    n = n + 1
                    record(n) = bas(i)%influences%gwi(j)%halflife_rise%time%value
                    n = n + 1
                    record(n) = bas(i)%influences%gwi(j)%halflife_fall%time%value
                else
                    n = n + 3
                endif
            enddo
            write(iul, trim(fmt)) bas(i)%id_watershed, trim(bas(i)%name), record
        enddo
        end associate

        close(iul)
    end subroutine

    subroutine write_metrics_watertable(name, crit, watershed_tree)
        character(len=*), intent(in) :: name
        type(metrics_groundwater), intent(in) :: crit(:)
        type(tree), intent(in) :: watershed_tree

        call write_metrics(name, crit, watershed_tree)
    end subroutine

    subroutine write_metrics_riverflow(name, crit, watershed_tree)
        character(len=*), intent(in) :: name
        type(metrics_riverflow), intent(in) :: crit(:)
        type(tree), intent(in) :: watershed_tree

        call write_metrics(name, crit, watershed_tree)
    end subroutine

    subroutine write_metrics(name, crit, watershed_tree)
        character(len=*), intent(in) :: name
        class(abstract_metrics), intent(in) :: crit(:)
        type(tree), intent(in) :: watershed_tree

        real, allocatable :: metrics(:)
        character(len=16), allocatable :: header(:)
        character(len=64) :: fmt
        integer :: i
        integer :: iul, ierr
        integer :: n

        n = 0

        select type(crit)
        class is (metrics_groundwater)
            allocate(header(3))
            allocate(metrics(1))
            header(1) = "ID"
            header(2) = "Name"
            header(3) = "NSE"
            n = 1
        class is (metrics_riverflow)
            allocate(header(12))
            allocate(metrics(10))
            header(1) = "ID"
            header(2) = "Name"
            header(3) = "NSE"
            header(4) = "KGE"
            header(5) = "KGE_2012"
            header(6) = "NSE_sqrt"
            header(7) = "KGE_sqrt"
            header(8) = "KGE_2012_sqrt"
            header(9) = "NSE_log"
            header(10) = "KGE_log"
            header(11) = "KGE_2012_log"
            header(12) = "Ratio"
            n = 10
        class default
            allocate(header(3))
        end select

        open(action='write', file=trim(name), iostat=ierr, newunit=iul)

        write(fmt, '("(", I0, "(A13, ", A, "), A13)")') &
            size(header) - 1, '";"'
        write(iul, trim(fmt)) (trim(header(i)), i = 1, size(header))
            
        if (n == 1) then
            write(fmt, '("(I13, ", A, ", A13, ", A, ", F13.2)")') '";"', '";"'
        else
            write(fmt, '("(I13, ", A, ", A13, ", A, ", " I0, "(F13.2, ", A, "), F13.2)")') &
                '";"', '";"', n - 1, '";"'
        endif

        do i = 1, watershed_tree%nwatershed
            metrics(1) = crit(i)%nse
            select type(crit)
            class is (metrics_riverflow)
                metrics(2) = crit(i)%kge
                metrics(3) = crit(i)%kge_2012
                metrics(4) = crit(i)%nse_sqrt
                metrics(5) = crit(i)%kge_sqrt
                metrics(6) = crit(i)%kge_2012_sqrt
                metrics(7) = crit(i)%nse_log
                metrics(8) = crit(i)%kge_log
                metrics(9) = crit(i)%kge_2012_log
                metrics(10) = crit(i)%ratio
            end select
            write(iul, trim(fmt)) watershed_tree%watersheds(i)%id_watershed, &
                trim(watershed_tree%watersheds(i)%name), metrics
        enddo

        close(iul)
    end subroutine

    subroutine write_riverflow(self, name, watershed_tree, istart, iend)
        class(output_collection), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(tree), intent(in) :: watershed_tree
        integer, optional, intent(in) :: istart
        integer, optional, intent(in) :: iend

        call self%write_output( &
            name, self%riverflow, watershed_tree, istart, iend &
        )
    end subroutine

    subroutine write_watertable(self, name, watershed_tree, istart, iend)
        class(output_collection), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(tree), intent(in) :: watershed_tree
        integer, optional, intent(in) :: istart
        integer, optional, intent(in) :: iend

        call self%write_output( &
            name, self%watertable, watershed_tree, istart, iend &
        )
    end subroutine

    subroutine write_output(self, name, field, watershed_tree, istart, iend)
        class(output_collection), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(output), intent(inout) :: field
        type(tree), intent(in) :: watershed_tree
        integer, optional, intent(in) :: istart
        integer, optional, intent(in) :: iend

        integer :: kstart
        integer :: kend

        kstart = 1
        if (present(istart)) kstart = istart
        kend = size(self%dates)
        if (present(iend)) kend = iend

        ! Per variables
        call field%write( &
            trim(name), &
            watershed_tree%watersheds, &
            self%dates, &
            istart, iend &
        )
    end subroutine

    subroutine write_budget(self, dir, watershed_tree)
        class(output_collection), intent(inout) :: self
        character(len=*), intent(in) :: dir
        type(tree), intent(in) :: watershed_tree

        integer :: i, j, k
        integer :: iul
        integer :: ierr
        integer :: n, ngw

        character(len=1000) :: label
        character(len=100), allocatable :: header(:)
        character(len=21) :: gw_header(5)
        character(len=64) :: fmt
        real, allocatable :: record(:)

        n = 14
        ngw = 5
        allocate(header(n + 1 + ngw * watershed_tree%tsizes%ngw_reservoir))
        allocate(record(n + ngw * watershed_tree%tsizes%ngw_reservoir))

        gw_header(1) = "Gw_baseflow."
        gw_header(2) = "Gw_drainage."
        gw_header(3) = "Gw_exchanges."
        gw_header(4) = "Gw_overflow."
        gw_header(5) = "Gw_h."

        ! Per watersheds
        header(1) = "Date"
        header(2) = "Rainfall"
        header(3) = "Snow"
        header(4) = "PET"
        header(5) = "UPET"
        header(6) = "AET"
        header(7) = "Total_runoff"
        header(8) = "H_snow"
        header(9) = "H_thorn"
        header(10) = "H_prog"
        header(11) = "Soil_runoff"
        header(12) = "Soil_overflow"
        header(13) = "Soil_seepage"
        header(14) = "H_soil"
        header(15) = "GW_unmet_pump"
        do i = 1, watershed_tree%tsizes%ngw_reservoir
            do j = 1, ngw
                write(header(1 + n +  (i - 1) * ngw + j), "(A, I0)") trim(gw_header(j)), i
            enddo
        enddo

        do i = 1, watershed_tree%nwatershed
            write(label, "(A, I0, A)") trim(dir)// &
                "/watershed_", watershed_tree%watersheds(i)%id_watershed, ".csv"

            open(action='write', file=trim(label), iostat=ierr, newunit=iul)

            write(fmt, '("(", I10, "(A19, ", A, "), A19)")') &
                size(header) - 1, '";"'
            write(iul, trim(fmt)) (trim(header(j)), j = 1, size(header))

            write(fmt, '("(A, ", A, I0, "(F19.5, ", A, "), F19.5)")') &
                '";"', size(record) - 1, '";"'

            do j = 1, self%riverflow%ntimestep
                record(1) = self%rainfall%data(j, i)
                record(2) = self%snow%data(j, i)
                record(3) = self%pet%data(j, i)
                record(4) = self%upet%data(j, i)
                record(5) = self%aet%data(j, i)
                record(6) = self%total_runoff%data(j, i)
                record(7) = self%h_snow%data(j, i)
                record(8) = self%h_thorn%data(j, i)
                record(9) = self%h_prog%data(j, i)
                record(10) = self%runoff%data(j, i)
                record(11) = self%runoff_overflow%data(j, i)
                record(12) = self%seepage%data(j, i)
                record(13) = self%h_soil%data(j, i)
                record(14) = self%gw_unmet_pump%data(j, i)
                do k = 1, watershed_tree%tsizes%ngw_reservoir
                    record(n + (k - 1) * ngw + 1) = self%baseflow(k)%data(j, i)
                    record(n + (k - 1) * ngw + 2) = self%drainage(k)%data(j, i)
                    record(n + (k - 1) * ngw + 3) = self%exchanges_flow(k)%data(j, i)
                    record(n + (k - 1) * ngw + 4) = self%gw_overflow(k)%data(j, i)
                    record(n + (k - 1) * ngw + 5) = self%gw_state(k)%data(j, i)
                enddo
                write(iul, trim(fmt)) self%dates(j)%strftime("%F %H:%M:%S"), record
            enddo
            
            close(iul)
        enddo
    end subroutine

    subroutine write_states(self, name, watershed_tree)
        class(output_collection), intent(inout) :: self
        character(len=*), intent(in) :: name
        type(tree), intent(in) :: watershed_tree

        call self%final_states%to_file( &
            name, watershed_tree%watersheds%id_watershed &
        )
    end subroutine
end module mod_output_collection