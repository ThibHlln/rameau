module mod_tree
    use serde_error

    use mod_io
    use mod_basin
    use mod_states_control

    implicit none

    type, public :: tree
        integer :: nbasin = 0
        integer :: nconfl = 0
        type(basin), allocatable :: basins(:)
        integer :: ngw_reservoir = 0
    contains
        procedure :: set_nconfl
        procedure :: read_tree_from_file
        procedure :: config_tree_from_file
        procedure :: set_strahler_order
        procedure :: set_ngw_reservoir
        procedure :: set_meteo
        procedure :: get_states
        procedure :: set_states
        !procedure :: set_values_sameas
        !procedure :: process_param_for_opti
    end type

contains

    subroutine config_tree_from_file(self, file, error)
        class(tree), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        call get_nbasin_from_file(file, self%nbasin, error)
        if (allocated(error)) return

        if (allocated(self%basins)) deallocate(self%basins)
        allocate(self%basins(self%nbasin))

        call self%read_tree_from_file(file, error)
        if (allocated(error)) return

        call self%set_nconfl()

        call self%set_strahler_order()
    end subroutine

    subroutine get_nbasin_from_file(file, nbasin, error)
        character(len=*), intent(in) :: file
        integer, intent(out) :: nbasin
        type(error_type), allocatable, intent(out) :: error

        call count_lines(file, nbasin, 1, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_nconfl(self)
        class(tree), intent(inout) :: self
        logical, allocatable :: mask(:)

        allocate(mask(self%nbasin))
        mask(:) = .false.
        where(self%basins(:)%is_confluence) mask(:) = .true.
        self%nconfl = count(mask)
        deallocate(mask)
    end subroutine

    subroutine set_ngw_reservoir(self)
        ! Set the maximum number of gw reservoirs among all the basins
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, size(self%basins)
            if (self%ngw_reservoir < size(self%basins(i)%gw%res)) then
                self%ngw_reservoir = size(self%basins(i)%gw%res)
            endif
        enddo
    end subroutine

    subroutine set_meteo(self)
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, size(self%basins)
            if (.not. allocated(self%basins(i)%meteo%zones)) then
                allocate(self%basins(i)%meteo%zones(1))
                self%basins(i)%meteo%zones(1) = self%basins(i)%ibasin
            endif
            if (.not. allocated(self%basins(i)%meteo%weights)) then
                allocate(self%basins(i)%meteo%weights(1))
                self%basins(i)%meteo%weights(1) = 1
            endif
        enddo
    end subroutine

    subroutine get_states(self, statesc)
        class(tree), intent(inout) :: self
        type(states_control), intent(inout) :: statesc

        integer :: i, j

        statesc%states(:)%h_snow = self%basins(:)%snow%h
        statesc%states(:)%r_snow = self%basins(:)%snow%r
        statesc%states(:)%h_thornthwaite = self%basins(:)%thornthwaite%sw
        statesc%states(:)%h_edijatno = self%basins(:)%edijatno%sw
        statesc%states(:)%h_transfer = self%basins(:)%transfer%h
        do i=1, self%nbasin
            do j=1, size(self%basins(i)%gw%res)
                statesc%states(i)%h_groundwater(j) = self%basins(i)%gw%res(j)%h
            enddo
        enddo
    end subroutine

    subroutine set_states(self, statesc)
        class(tree), intent(inout) :: self
        type(states_control), intent(in) :: statesc

        integer :: i, j

        self%basins(:)%snow%h = statesc%states(:)%h_snow
        self%basins(:)%snow%r = statesc%states(:)%r_snow
        self%basins(:)%thornthwaite%sw = statesc%states(:)%h_thornthwaite
        self%basins(:)%edijatno%sw = statesc%states(:)%h_edijatno
        self%basins(:)%transfer%h = statesc%states(:)%h_transfer
        do i=1, self%nbasin
            do j=1, size(self%basins(i)%gw%res)
                self%basins(i)%gw%res(j)%h = statesc%states(i)%h_groundwater(j)
            enddo
        enddo
    end subroutine

    subroutine read_tree_from_file(self, file, error)
        class(tree), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        integer :: ierr
        integer :: i
        integer :: iul
        character(len=1024) :: message
        integer, allocatable :: iconfl(:)
        character(len=1024), allocatable :: names_basin(:)
        integer, allocatable :: id_basin(:)
        integer, allocatable :: id_downstream(:)

        allocate(id_basin(self%nbasin))
        allocate(iconfl(self%nbasin))
        allocate(names_basin(self%nbasin))
        allocate(id_downstream(self%nbasin))
        iconfl(:) = 0
        names_basin(:) = ''
        id_basin(:) = 0
        id_downstream(:) = 0

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        do i=1, self%nbasin
            read(iul, *, iostat=ierr) id_basin(i), id_downstream(i), &
                iconfl(i), names_basin(i)
            self%basins(i)%name = trim(names_basin(i))
            self%basins(i)%id_basin = id_basin(i)
            self%basins(i)%ibasin = i
            self%basins(i)%id_downstream = id_downstream(i)
            if (iconfl(i) /= 0) then
                self%basins(i)%is_confluence = .true.
            endif
            if (ierr > 0) then
                write(message, *) 'Error in reading "', file, " line ", i + 1
                call fatal_error(error, trim(message))
                return
            else if (ierr < 0) then
                write(message, *) 'End of file "', file, " encountered"
                call fatal_error(error, trim(message))
                return
            endif
        end do

        close(iul)
        deallocate(iconfl)
        deallocate(names_basin)
        deallocate(id_basin)
        deallocate(id_downstream)
    end subroutine

    subroutine set_strahler_order(self)
        class(tree), intent(inout) :: self

        integer :: i, j
        integer :: jupstream, jsource
        integer :: id, id_us
        integer :: num_us
        integer :: order
        logical :: mask(self%nbasin)

        integer, allocatable :: id_sources(:)
        integer, allocatable :: order_us(:)

        integer :: order_max

        associate(id_basin => self%basins(:)%id_basin, &
            id_downstream => self%basins(:)%id_downstream)
        ! Definition of downstream/upstream basins for each basin
        jsource = 0
        do i = 1, self%nbasin
            self%basins(i)%idownstream = findloc(id_basin(:), id_downstream(i), dim=1)
            mask(:) = .false.
            where(id_downstream(:) == id_basin(i)) mask(:) = .true.
            if (allocated(self%basins(i)%iupstream)) deallocate(self%basins(i)%iupstream)
            allocate(self%basins(i)%iupstream(count(mask)))
            if (size(self%basins(i)%iupstream) == 0) then
                jsource = jsource + 1
                self%basins(i)%is_source = .true.
            else
                jupstream = 0
                do j = 1, self%nbasin
                    if (id_downstream(j) == id_basin(i)) then
                        jupstream = jupstream + 1
                        self%basins(i)%iupstream(jupstream) = j
                    endif
                enddo
            endif
        enddo
        ! Definition of the river sources
        allocate(id_sources(jsource))
        jsource = 0
        do i = 1, self%nbasin
            if (self%basins(i)%is_source) then
                jsource = jsource + 1
                id_sources(jsource) = i
            endif
        enddo
        ! Definition of the Strahler order
        do i = 1, size(id_sources)
            id = id_sources(i)
            self%basins(id)%strahler_order = 1

            id = self%basins(id)%idownstream
            do while (id > 0)
                num_us = size(self%basins(id)%iupstream)
                if (num_us == 1) then
                    id_us = self%basins(id)%iupstream(1)
                    self%basins(id)%strahler_order = self%basins(id_us)%strahler_order
                else if (num_us > 1) then
                    allocate(order_us(num_us))
                    do j = 1, num_us
                        id_us = self%basins(id)%iupstream(j)
                        order_us(j) = self%basins(id_us)%strahler_order
                    enddo
                    order_max = maxval(order_us)
                    mask(:size(order_us)) = .false.
                    where(order_us(:) == order_max) mask(:size(order_us)) = .true.
                    order = count(mask(:size(order_us)))
                    if (order == 1) then
                        self%basins(id)%strahler_order = order_max
                    else if (order > 1) then
                        self%basins(id)%strahler_order = order_max + 1
                    endif
                    deallocate(order_us)
                endif
                id = self%basins(id)%idownstream
            enddo
        enddo
        deallocate(id_sources)
        
        end associate
    end subroutine

    !subroutine apply_opti_sameas(par)
    !    type(parameter), intent(inout) :: par(:)

    !    where(par%sameas /= 0) par%opti = .false.
    !    where(par%opti)
    !        where(par%value < par%lower) par%value = par%lower + 1e-4
    !        where(par%value > par%upper) par%value = par%lower - 1e-4
    !    end where
    !end subroutine

    !subroutine process_param_for_opti(self)
    !    class(tree), intent(inout) :: self

    !    integer :: i, j
    !    type(parameter), allocatable :: ttime(:)

    !    allocate(ttime(self%nbasin))

    !    call apply_opti_sameas(self%basins(:)%correction%area)
    !    call apply_opti_sameas(self%basins(:)%correction%rainfall)
    !    call apply_opti_sameas(self%basins(:)%correction%pet)
    !    call apply_opti_sameas(self%basins(:)%river%concentration%time)
    !    call apply_opti_sameas(self%basins(:)%river%propagation%time)
    !    call apply_opti_sameas(self%basins(:)%thornthwaite%capacity)
    !    call apply_opti_sameas(self%basins(:)%edijatno%capacity)
    !    call apply_opti_sameas(self%basins(:)%pumping%river%halflife_rise%time)
    !    call apply_opti_sameas(self%basins(:)%pumping%river%halflife_fall%time)
    !    call apply_opti_sameas(self%basins(:)%pumping%gw%halflife_rise%time)
    !    call apply_opti_sameas(self%basins(:)%pumping%gw%halflife_fall%time)
    !    call apply_opti_sameas(self%basins(:)%transfer%runoffseepage)
    !    call apply_opti_sameas(self%basins(:)%transfer%overflow%threshold)
    !    call apply_opti_sameas(self%basins(:)%transfer%overflow%halflife%time)
    !    call apply_opti_sameas(self%basins(:)%gw%storage%coefficient)
    !    call apply_opti_sameas(self%basins(:)%snow%max_retention)
    !    call apply_opti_sameas(self%basins(:)%snow%soil_melting)
    !    call apply_opti_sameas(self%basins(:)%snow%correction%temperature)
    !    call apply_opti_sameas(self%basins(:)%snow%correction%evaporation)
    !    call apply_opti_sameas(self%basins(:)%snow%correction%rainfall_melting)
    !    call apply_opti_sameas(self%basins(:)%snow%degree_day%coefficient)
    !    call apply_opti_sameas(self%basins(:)%snow%degree_day%temperature)
    !    do i = 1, self%ngw_reservoir
    !        ttime = [(self%basins(j)%gw%res(i)%halflife%tdrain, &
    !            j = 1, self%nbasin)]
    !        call apply_opti_sameas(ttime)
    !        do j = 1, self%nbasin
    !            self%basins(j)%gw%res(i)%halflife%tdrain = ttime(j)
    !        enddo
    !        ttime = [(self%basins(j)%gw%res(i)%halflife%tbaseflow, &
    !            j = 1, self%nbasin)]
    !        call apply_opti_sameas(ttime)
    !        do j = 1, self%nbasin
    !            self%basins(j)%gw%res(i)%halflife%tbaseflow = ttime(j)
    !        enddo
    !        ttime = [(self%basins(j)%gw%res(i)%exchanges, &
    !            j = 1, self%nbasin)]
    !        call apply_opti_sameas(ttime)
    !        do j = 1, self%nbasin
    !            self%basins(j)%gw%res(i)%exchanges = ttime(j)
    !        enddo
    !        ttime = [(self%basins(j)%gw%res(i)%halflife%time, &
    !            j = 1, self%nbasin)]
    !        call apply_opti_sameas(ttime)
    !        do j = 1, self%nbasin
    !            self%basins(j)%gw%res(i)%halflife%time = ttime(j)
    !        enddo
    !        ttime = [(self%basins(j)%gw%res(i)%overflow%threshold, &
    !            j = 1, self%nbasin)]
    !        call apply_opti_sameas(ttime)
    !        do j = 1, self%nbasin
    !            self%basins(j)%gw%res(i)%overflow%threshold = ttime(j)
    !        enddo
    !    enddo
    !end subroutine

    !subroutine set_values_sameas(self)
    !    class(tree), intent(inout) :: self

    !    integer :: nres
    !    integer :: i, j, k
    !    type(parameter), allocatable :: ttime(:)

    !    associate(basins => self%basins)

    !    allocate(ttime(self%nbasin))

    !    do i = 1, self%nbasin
    !        nres = size(basins(i)%gw%res)
    !        call apply_sameas(basins(:)%correction%rainfall, &
    !             basins(i)%id_basin, basins(i)%correction%rainfall%value)
    !        call apply_sameas(basins(:)%correction%pet, &
    !            basins(i)%id_basin, basins(i)%correction%pet%value)
    !        call apply_sameas(basins(:)%correction%area, &
    !            basins(i)%id_basin, basins(i)%correction%area%value)
    !        call apply_sameas(basins(:)%river%concentration%time, &
    !            basins(i)%id_basin, basins(i)%river%concentration%time%value)
    !        call apply_sameas(basins(:)%river%propagation%time, &
    !            basins(i)%id_basin, basins(i)%river%propagation%time%value)
    !        call apply_sameas(basins(:)%thornthwaite%capacity, &
    !            basins(i)%id_basin, basins(i)%thornthwaite%capacity%value)
    !        call apply_sameas(basins(:)%edijatno%capacity, &
    !            basins(i)%id_basin, basins(i)%edijatno%capacity%value)
    !        call apply_sameas(basins(:)%pumping%river%halflife_rise%time, &
    !            basins(i)%id_basin, basins(i)%pumping%river%halflife_rise%time%value)
    !        call apply_sameas(basins(:)%pumping%river%halflife_fall%time, &
    !            basins(i)%id_basin, basins(i)%pumping%river%halflife_fall%time%value)
    !        call apply_sameas(basins(:)%pumping%gw%halflife_rise%time, &
    !            basins(i)%id_basin, basins(i)%pumping%gw%halflife_rise%time%value)
    !        call apply_sameas(basins(:)%pumping%gw%halflife_fall%time, &
    !            basins(i)%id_basin, basins(i)%pumping%gw%halflife_fall%time%value)
    !        call apply_sameas(basins(:)%transfer%halflife%time, &
    !            basins(i)%id_basin, basins(i)%transfer%halflife%time%value)
    !        call apply_sameas(basins(:)%transfer%runoffseepage, &
    !            basins(i)%id_basin, basins(i)%transfer%runoffseepage%value)
    !        call apply_sameas(basins(:)%transfer%overflow%threshold, &
    !            basins(i)%id_basin, basins(i)%transfer%overflow%threshold%value)
    !        call apply_sameas(basins(:)%transfer%overflow%halflife%time, &
    !            basins(i)%id_basin, basins(i)%transfer%overflow%halflife%time%value)
    !        call apply_sameas(basins(:)%gw%storage%coefficient, &
    !            basins(i)%id_basin, basins(i)%gw%storage%coefficient%value)
    !        call apply_sameas(basins(:)%snow%max_retention, &
    !            basins(i)%id_basin, basins(i)%snow%max_retention%value)
    !        call apply_sameas(basins(:)%snow%soil_melting, &
    !            basins(i)%id_basin, basins(i)%snow%soil_melting%value)
    !        call apply_sameas(basins(:)%snow%correction%temperature, &
    !            basins(i)%id_basin, basins(i)%snow%correction%temperature%value)
    !        call apply_sameas(basins(:)%snow%correction%evaporation, &
    !            basins(i)%id_basin, basins(i)%snow%correction%evaporation%value)
    !        call apply_sameas(basins(:)%snow%correction%rainfall_melting, &
    !            basins(i)%id_basin, basins(i)%snow%correction%rainfall_melting%value)
    !        call apply_sameas(basins(:)%snow%degree_day%coefficient, &
    !            basins(i)%id_basin, basins(i)%snow%degree_day%coefficient%value)
    !        call apply_sameas(basins(:)%snow%degree_day%temperature, &
    !            basins(i)%id_basin, basins(i)%snow%degree_day%temperature%value)

    !        do j = 1, nres
    !            ttime = [(basins(k)%gw%res(j)%halflife%tdrain, &
    !                k = 1, self%nbasin)]
    !            call apply_sameas(ttime, &
    !                basins(i)%id_basin, basins(i)%gw%res(j)%halflife%tdrain%value)
    !            ttime = [(basins(k)%gw%res(j)%halflife%tbaseflow, &
    !                k = 1, self%nbasin)]
    !            call apply_sameas(ttime, &
    !                basins(i)%id_basin, basins(i)%gw%res(j)%halflife%tbaseflow%value)
    !            ttime = [(basins(k)%gw%res(j)%exchanges, &
    !                k = 1, self%nbasin)]
    !            call apply_sameas(ttime, &
    !                basins(i)%id_basin, basins(i)%gw%res(j)%exchanges%value)
    !            ttime = [(basins(k)%gw%res(j)%overflow%halflife%time, &
    !                k = 1, self%nbasin)]
    !            call apply_sameas(ttime, &
    !                basins(i)%id_basin, basins(i)%gw%res(j)%overflow%halflife%time%value)
    !            ttime = [(basins(k)%gw%res(j)%overflow%threshold, &
    !                k = 1, self%nbasin)]
    !            call apply_sameas(ttime, &
    !                basins(i)%id_basin, basins(i)%gw%res(j)%overflow%threshold%value)
    !        enddo
    !    enddo
    !    end associate
    !end subroutine

    !subroutine apply_sameas(par, id, val)
    !    type(parameter), intent(inout) :: par(:)
    !    integer, intent(in) :: id
    !    real, intent(in) :: val

    !    where(par(:)%sameas == id) par(:)%value = val
    !end subroutine
end module mod_tree