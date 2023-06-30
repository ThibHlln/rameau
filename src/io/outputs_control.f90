module mod_outputs_control
    use serde_error
    use iso_c_binding, only : c_int16_t, c_null_char

    use datetime_module

    use mod_output
    use mod_tree
    use mod_criteria
    use mod_basin_record
    use mod_common_record

    implicit none

    interface
        function mkdir(path, mode) bind(c, name="mkdir")
            use iso_c_binding
            integer(c_int) :: mkdir
            character(kind=c_char, len=1) :: path(*)
            integer(c_int16_t), value :: mode
        end function mkdir
    end interface

    type :: output_control
        type(output) :: riverflow
        type(output) :: watertable

        type(output) :: total_runoff
        type(output) :: aet
        type(output) :: upet

        type(output) :: runoff
        type(output) :: seepage
        type(output) :: runoff_overflow

        type(output) :: riverflow_local

        type(output), allocatable :: baseflow(:)
        type(output), allocatable :: drainage(:)
        type(output), allocatable :: exchanges_flow(:)
        type(output), allocatable :: gw_overflow(:)
        type(output), allocatable :: gw_state(:)
        character(len=1000) :: simulation_name
        type(datetime), allocatable :: dates(:)

        real, allocatable :: forecast_results(:, :, :, :)

        type(criteria_riverflow), allocatable :: crit_river(:)
        type(criteria_groundwater), allocatable :: crit_gw(:)
        type(criteria_riverflow), allocatable :: crit_opti_river(:)
        type(criteria_groundwater), allocatable :: crit_opti_gw(:)
    contains
        procedure :: init => init_outputs
        procedure, private :: create_directory
        procedure :: write_outputs
        procedure :: write_parameters
        procedure :: write_criteria
        procedure :: write_forecasts
        procedure :: write_budget
        procedure :: write_optimized_toml
    end type output_control

contains

    subroutine init_outputs(self, name, ntimesteps, dates, basin_tree)
        class(output_control), intent(inout) :: self
        character(len=*), intent(in) :: name
        integer, intent(in) :: ntimesteps
        type(tree), intent(in) :: basin_tree
        type(datetime), intent(in) :: dates(:)

        integer :: nbasin
        integer :: i
        integer :: m

        nbasin = basin_tree%nbasin
        if (allocated(self%dates)) deallocate(self%dates)
        allocate(self%dates(size(dates)))
        self%dates = dates

        write(self%simulation_name, '("outputs-", A)') trim(name)

        call self%total_runoff%init(ntimesteps, nbasin)
        call self%aet%init(ntimesteps, nbasin)
        call self%upet%init(ntimesteps, nbasin)

        call self%runoff%init(ntimesteps,nbasin)
        call self%seepage%init(ntimesteps, nbasin)
        call self%runoff_overflow%init(ntimesteps, nbasin)

        call self%riverflow%init(ntimesteps, nbasin)
        call self%riverflow_local%init(ntimesteps, nbasin)

        call self%watertable%init(ntimesteps, nbasin)
        self%watertable%nodata = 9999.

        if (allocated(self%gw_state)) deallocate(self%gw_state)
        if (allocated(self%baseflow)) deallocate(self%baseflow)
        if (allocated(self%exchanges_flow)) deallocate(self%exchanges_flow)
        if (allocated(self%drainage)) deallocate(self%drainage)
        if (allocated(self%gw_overflow)) deallocate(self%gw_overflow)
        allocate(self%gw_state(basin_tree%ngw_reservoir))
        allocate(self%baseflow(basin_tree%ngw_reservoir))
        allocate(self%exchanges_flow(basin_tree%ngw_reservoir))
        allocate(self%drainage(basin_tree%ngw_reservoir))
        allocate(self%gw_overflow(basin_tree%ngw_reservoir))
        do i = 1, basin_tree%ngw_reservoir
            call self%gw_state(i)%init(ntimesteps, nbasin)
            call self%baseflow(i)%init(ntimesteps, nbasin)
            call self%exchanges_flow(i)%init(ntimesteps, nbasin)
            call self%drainage(i)%init(ntimesteps, nbasin)
            call self%gw_overflow(i)%init(ntimesteps, nbasin)
        enddo

        if (allocated(self%crit_gw)) deallocate(self%crit_gw)
        allocate(self%crit_gw(nbasin))

        if (allocated(self%crit_river)) deallocate(self%crit_river)
        allocate(self%crit_river(nbasin))

        if (allocated(self%crit_opti_gw)) deallocate(self%crit_opti_gw)
        allocate(self%crit_opti_gw(nbasin))

        if (allocated(self%crit_opti_river)) deallocate(self%crit_opti_river)
        allocate(self%crit_opti_river(nbasin))

    end subroutine init_outputs

    subroutine create_directory(self, yname, error)
        class(output_control), intent(inout) :: self
        character(len=*), intent(in) :: yname
        type(error_type), allocatable, intent(out) :: error

        integer :: i
        character(len=:), allocatable :: name
        logical :: ex

        name = trim(adjustl(yname))

        inquire(directory=name, exist=ex)

        if (.not. ex) then
            i = mkdir(name//C_NULL_CHAR, int(o'770', c_int16_t))
            if (i /= 0) then
                call fatal_error(error, "Cannot create "//name//" directory")
                return
            endif
        endif
    end subroutine create_directory

    subroutine write_parameters(self, basin_tree)
        class(output_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree

        integer :: i, j
        integer :: iul, ierr
        integer :: n
        character(len=512) :: label
        real, allocatable :: record(:)
        character(len=64), allocatable :: header(:)
        character(len=64) :: gw_header(5)
        character(len=32) :: fmt

        n = 23
        allocate(header(n + 5 * basin_tree%ngw_reservoir))
        allocate(record(n + 5 * basin_tree%ngw_reservoir))

        record(:) = 0.0

        header(1:23) = [ &
            "Rainfall_corr", &
            "PET_corr     ", &
            "Area_corr    ", &
            "Conc_time    ", &
            "Prop_time    ", &
            "Thorn_cap    ", &
            "Progr_cap    ", &
            "Trans_hl_seep", &
            "Trans_coeff  ", &
            "Overflow_thre", &
            "Overflow_hl  ", &
            "Snow_max_ret ", &
            "Snow_soil_mel", &
            "Snow_temp_cor", &
            "Snow_evap cor", &
            "Snow_rain_cor", &
            "Snow_deg_coef", &
            "Snow_deg_temp", &
            "Pump_riv_rise", &
            "Pump_riv_fall", &
            "Pump_gw_rise ", &
            "Pump_gw_fall ", &
            "Gw_storage   " &
        ]

        gw_header = [ &
            "Gw_draiage.", &
            "Gw_baseflo.", &
            "Gw_exchang.", &
            "Gw_thresho.", &
            "Gw_overflo." &
        ]

        do i = 1, basin_tree%ngw_reservoir
            do j = 1, size(gw_header)
                write(header(n  + 5 * (i-1) + j), "(A, I0)") trim(gw_header(j)), i
            enddo
        enddo

        write(label, *) trim(adjustl(self%simulation_name))// &
            "/parameters.csv"

        open(action='write', file=trim(label), iostat=ierr, newunit=iul)

        write(fmt, '("(", I0, "(A13, ", A, "), A13)")') &
            size(header) - 1, '";"'
        write(iul, trim(fmt)) (trim(header(i)), i = 1, size(header))
            
        write(fmt, '("(", I0, "(F13.2, ", A, "), F13.2)")') &
            size(header) - 1, '";"'

        associate(bas => basin_tree%basins)
        do i = 1, basin_tree%nbasin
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
            record(19) = bas(i)%pumping%river%halflife_rise%time%value
            record(20) = bas(i)%pumping%river%halflife_fall%time%value
            record(21) = bas(i)%pumping%gw%halflife_rise%time%value
            record(22) = bas(i)%pumping%gw%halflife_fall%time%value
            record(23) = bas(i)%gw%storage%coefficient%value
            do j = 1, basin_tree%ngw_reservoir
                if (j <= size(bas(j)%gw%res)) then
                    record(n + 5 * (j-1) + 1) = bas(i)%gw%res(j)%halflife%tdrain%value
                    record(n + 5 * (j-1) + 2) = bas(i)%gw%res(j)%halflife%tbaseflow%value
                    record(n + 5 * (j-1) + 3) = bas(i)%gw%res(j)%exchanges%value
                    record(n + 5 * (j-1) + 4) = bas(i)%gw%res(j)%overflow%halflife%time%value
                    record(n + 5 * (j-1) + 5) = bas(i)%gw%res(j)%overflow%threshold%value
                endif
            enddo
            write(iul, trim(fmt)) record
        enddo
        end associate

        close(iul)
    end subroutine write_parameters

    subroutine write_criteria(self, crit, error)
        class(output_control), intent(inout) :: self
        class(abstract_criteria), intent(in) :: crit(:)
        type(error_type), allocatable, intent(out) :: error

        real, allocatable :: criteria(:)
        character(len=16), allocatable :: header(:)
        character(len=512) :: label
        character(len=32) :: fmt
        integer :: i
        integer :: iul, ierr

        call self%create_directory(self%simulation_name, error)
        if (allocated(error)) return

        select type(crit)
        class is (criteria_groundwater)
            allocate(header(1))
            allocate(criteria(1))
            header = ["Nash"]
            write(label, *) trim(adjustl(self%simulation_name))// &
                "/criteria_watertable.csv"
        class is (criteria_riverflow)
            allocate(header(7))
            allocate(criteria(7))
            header = ["Nash", "KGE", "KGE_2012", "Nash_sqrt", "KGE_sqrt",  &
                "KGE_2012_sqrt", "Ratio"]
            write(label, *) trim(adjustl(self%simulation_name))// &
                "/criteria_riverflow.csv"
        end select

        open(action='write', file=trim(label), iostat=ierr, newunit=iul)

        if (size(header) == 1) then
            write(fmt, '("(A13)")')
        else
            write(fmt, '("(", I0, "(A13, ", A, "), A13)")') &
                size(header) - 1, '";"'
        endif
        write(iul, trim(fmt)) (trim(header(i)), i = 1, size(header))
            
        if (size(header) == 1) then
            write(fmt, '("(F13.2)")')
        else
            write(fmt, '("(", I0, "(F13.2, ", A, "), F13.2)")') &
                size(header) - 1, '";"'
        endif

        do i = 1, size(crit)
            criteria(1) = crit(i)%nash
            select type(crit)
            class is (criteria_riverflow)
                criteria(3) = crit(i)%kge
                criteria(5) = crit(i)%kge_2012
                criteria(2) = crit(i)%nash_sqrt
                criteria(4) = crit(i)%kge_sqrt
                criteria(6) = crit(i)%kge_2012_sqrt
                criteria(7) = crit(i)%ratio
            end select
            write(iul, trim(fmt)) criteria
        enddo

        close(iul)
    end subroutine write_criteria

    subroutine write_outputs(self, basin_tree, error, istart, iend)
        class(output_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error
        integer, optional, intent(in) :: istart
        integer, optional, intent(in) :: iend

        character(len=100):: label
        integer :: i
        integer :: kstart
        integer :: kend

        kstart = 1
        if (present(istart)) kstart = istart
        kend = size(self%dates)
        if (present(iend)) kend = iend

        call self%create_directory(self%simulation_name, error)
        if (allocated(error)) return

        ! Per variables
        call self%riverflow%write( &
            trim(self%simulation_name)//"/riverflow.csv", &
            basin_tree%basins, &
            self%dates, &
            istart, iend &
        )
        call self%watertable%write( &
            trim(self%simulation_name)//"/watertable.csv", &
            basin_tree%basins, &
            self%dates, &
            istart, iend &
        )
    end subroutine

    subroutine write_budget(self, basin_tree, error)
        class(output_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree
        type(error_type), allocatable, intent(out) :: error

        integer :: i, j, k
        integer :: iul
        integer :: ierr
        integer :: n

        character(len=:), allocatable :: name
        character(len=1000) :: label
        character(len=100), allocatable :: header(:)
        character(len=100) :: gw_header(4)
        character(len=32) :: fmt
        real, allocatable :: record(:)

        name = trim(adjustl(self%simulation_name))//'/budget'
        call self%create_directory(name, error)
        if (allocated(error)) return

        n = 4
        allocate(header(n + 1 + 4 * basin_tree%ngw_reservoir))
        allocate(record(n + 4 * basin_tree%ngw_reservoir))

        gw_header = (/ &
            "Baseflow.", "Drainage.", "Exchanges.", "Groundwater_overflow." &
        /)

        ! Per basins
        header(1:n + 1) = (/ &
            "Date", "Total_runoff", "Runoff", "Seepage", &
            "Runoff_overflow" &
        /)
        do i = 1, basin_tree%ngw_reservoir
            do j = 1, size(gw_header)
                write(header((n + 1) * i + j), "(A, I0)") trim(gw_header(j)), i
            enddo
        enddo

        do i = 1, basin_tree%nbasin
            write(label, "(A, I0, A)") name// &
                "/basin_", basin_tree%basins(i)%id_basin, ".csv"

            open(action='write', file=trim(label), iostat=ierr, newunit=iul)

            write(fmt, '("(", I10, "(A, ", A, "), A)")') &
                size(header) - 1, '";"'
            write(iul, trim(fmt)) (trim(header(j)), j = 1, size(header))

            write(fmt, '("(A, ", A, I0, "(F15.5, ", A, "), F15.5)")') &
                '";"', size(header) - 1, '";"'

            do j = 1, self%riverflow%ntimesteps
                record(1) = self%total_runoff%data(j, i)
                record(2) = self%runoff%data(j, i)
                record(3) = self%seepage%data(j, i)
                record(4) = self%runoff_overflow%data(j, i)
                do k = 1, basin_tree%ngw_reservoir
                    record(n * k + 1) = self%baseflow(k)%data(j, i)
                    record(n * k + 2) = self%drainage(k)%data(j, i)
                    record(n * k + 3) = self%exchanges_flow(k)%data(j, i)
                    record(n * k + 4) = self%gw_overflow(k)%data(j, i)
                enddo
                write(iul, fmt) self%dates(j)%strftime("%FT%H:%M:%S"), record(:)
            enddo
            
            close(iul)
        enddo

    end subroutine write_budget

    subroutine write_forecasts(self, basin_tree, results, &
        variable, years, dates, error)
        class(output_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree
        character(len=*), intent(in) :: variable
        real, intent(in) :: results(:, :, :)
        integer, intent(in) :: years(:)
        type(datetime), intent(in) :: dates(:)
        type(error_type), allocatable, intent(out) :: error

        integer :: i, j
        integer :: iul, ierr
        character(len=:), allocatable :: name
        character(len=1000) :: label
        character(len=32) :: fmt

        name = trim(adjustl(self%simulation_name))//'/forecast'
        call self%create_directory(name, error)
        if (allocated(error)) return

        do i = 1, basin_tree%nbasin
            write(label, "(A, I0, A)") name// &
                "/"//trim(variable)//"_basin_", &
                basin_tree%basins(i)%id_basin, ".csv"

            open(action='write', file=trim(label), iostat=ierr, newunit=iul)

            ! Header
            if (size(years) == 1) then
                write(fmt, '("(A19,", A, " I15)")') '";"'
            else
                write(fmt, '("(A19,", A, I0, "(I15, ", A, "), I15)")') &
                    '";"', size(years) - 1, '";"'
            endif
            write(iul, trim(fmt)) "Date", years

            ! Data
            if (size(years) == 1) then
                write(fmt, '("(A,", A, " F15.5)")') '";"'
            else
                write(fmt, '("(A, ", A, I0, "(F15.5, ", A, "), F15.5)")') &
                    '";"', size(years) - 1, '";"'
            endif

            do j = 1, size(results, dim=1)
                write(iul, trim(fmt)) dates(j)%strftime("%FT%H:%M:%S"), &
                    results(j, i, :)
            enddo
            
            close(iul)
        enddo

    end subroutine write_forecasts

    subroutine write_optimized_toml(self, basin_tree, com, bas, error)
        class(output_control), intent(inout) :: self
        type(tree), intent(in) :: basin_tree
        type(common_record), intent(inout) :: com
        type(basin_record), intent(inout) :: bas
        type(error_type), allocatable, intent(out) :: error

        character(len=1000) :: label
        integer :: iul

        call self%create_directory(self%simulation_name, error)
        if (allocated(error)) return

        write(label, *) trim(adjustl(self%simulation_name))// &
            "/optimized_parameters.toml"
        ! Outputs
        bas%basin_tree = basin_tree
        call write_toml(label, com, bas)
    end subroutine write_optimized_toml

    subroutine write_toml(name, com, bas)
        character(len=*), intent(in) :: name
        type(common_record), intent(inout) :: com
        type(basin_record), intent(inout) :: bas

        integer :: iul

        open(file=trim(name), action='write', newunit=iul)
        call com%dump(iul)
        call bas%dump_basin(iul)
        close(iul)

    end subroutine write_toml
end module mod_outputs_control