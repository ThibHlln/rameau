module mod_tree
    use serde_error

    use mod_io
    use mod_watershed
    use mod_states_collection
    use mod_c_interface, only: c_setlocale

    implicit none

    type, public :: tree
        integer :: nwatershed = 0
        integer :: nconfl = 0
        type(watershed), allocatable :: watersheds(:)
        integer :: ngw_reservoir = 0
    contains
        procedure :: set_nconfl
        procedure :: read_tree_from_file
        procedure :: config_default_tree
        procedure :: config_tree_from_file
        procedure :: set_strahler_order
        procedure :: set_ngw_reservoir
        procedure :: set_meteo
        procedure :: set_obslim
        procedure :: get_states
        procedure :: set_states
    end type

contains

    subroutine config_default_tree(self)
        class(tree), intent(inout) :: self

        self%nwatershed = 1

        if (allocated(self%watersheds)) deallocate(self%watersheds)
        allocate(self%watersheds(self%nwatershed))

        self%watersheds(1)%id_watershed = 1
        self%watersheds(1)%iwatershed = 1
        self%watersheds(1)%id_downstream = 0
    end subroutine

    subroutine config_tree_from_file(self, file, error)
        class(tree), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        call get_nwatershed_from_file(file, self%nwatershed, error)
        if (allocated(error)) return

        if (allocated(self%watersheds)) deallocate(self%watersheds)
        allocate(self%watersheds(self%nwatershed))

        call self%read_tree_from_file(file, error)
        if (allocated(error)) return
    end subroutine

    subroutine get_nwatershed_from_file(file, nwatershed, error)
        character(len=*), intent(in) :: file
        integer, intent(out) :: nwatershed
        type(error_type), allocatable, intent(out) :: error

        call count_lines(file, nwatershed, 1, error)
        if (allocated(error)) return
    end subroutine

    subroutine set_nconfl(self)
        class(tree), intent(inout) :: self
        logical, allocatable :: mask(:)

        allocate(mask(self%nwatershed))
        mask = .false.
        where(self%watersheds%is_confluence) mask = .true.
        self%nconfl = count(mask)
        deallocate(mask)
    end subroutine

    subroutine set_ngw_reservoir(self)
        ! Set the maximum number of gw reservoirs among all the watersheds
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, size(self%watersheds)
            if (self%ngw_reservoir < size(self%watersheds(i)%gw%res)) then
                self%ngw_reservoir = size(self%watersheds(i)%gw%res)
            endif
        enddo
    end subroutine

    subroutine set_obslim(self)
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, self%nwatershed
            if (.not. allocated(self%watersheds(i)%river%obslim)) then
                allocate(self%watersheds(i)%river%obslim(2))
                self%watersheds(i)%river%obslim = [0.0, 0.0]
            endif
            if (.not. allocated(self%watersheds(i)%gw%obslim)) then
                allocate(self%watersheds(i)%gw%obslim(2))
                self%watersheds(i)%gw%obslim = [0.0, 0.0]
            endif
        enddo
    end subroutine

    subroutine set_meteo(self)
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, size(self%watersheds)
            if (.not. allocated(self%watersheds(i)%meteo%zones)) then
                allocate(self%watersheds(i)%meteo%zones(1))
                self%watersheds(i)%meteo%zones(1) = self%watersheds(i)%iwatershed
            endif
            if (.not. allocated(self%watersheds(i)%meteo%weights)) then
                allocate(self%watersheds(i)%meteo%weights(1))
                self%watersheds(i)%meteo%weights(1) = 1
            endif
        enddo
    end subroutine

    subroutine get_states(self, statesc)
        class(tree), intent(inout) :: self
        type(states_collection), intent(inout) :: statesc

        integer :: i, j

        statesc%states%h_snow = self%watersheds%snow%h
        statesc%states%r_snow = self%watersheds%snow%r
        statesc%states%h_thornthwaite = self%watersheds%thornthwaite%sw
        statesc%states%h_edijatno = self%watersheds%edijatno%sw
        statesc%states%h_transfer = self%watersheds%transfer%h
        statesc%states%h_pump_riv = self%watersheds%pumping%river%h
        statesc%states%h_pump_gw = self%watersheds%pumping%gw%h
        statesc%states%gm_pump_riv = self%watersheds%pumping%river%gm
        statesc%states%gm_pump_gw = self%watersheds%pumping%gw%gm
        do i=1, self%nwatershed
            do j=1, size(self%watersheds(i)%gw%res)
                statesc%states(i)%h_groundwater(j) = &
                    self%watersheds(i)%gw%res(j)%h
            enddo
        enddo
    end subroutine

    subroutine set_states(self, statesc)
        class(tree), intent(inout) :: self
        type(states_collection), intent(in) :: statesc

        integer :: i, j

        self%watersheds%snow%h = statesc%states%h_snow
        self%watersheds%snow%r = statesc%states%r_snow
        self%watersheds%thornthwaite%sw = statesc%states%h_thornthwaite
        self%watersheds%edijatno%sw = statesc%states%h_edijatno
        self%watersheds%transfer%h = statesc%states%h_transfer
        self%watersheds%pumping%river%h = statesc%states%h_pump_riv
        self%watersheds%pumping%gw%h = statesc%states%h_pump_gw
        self%watersheds%pumping%river%gm = statesc%states%gm_pump_riv
        self%watersheds%pumping%gw%gm = statesc%states%gm_pump_gw
        do i=1, self%nwatershed
            do j=1, size(self%watersheds(i)%gw%res)
                self%watersheds(i)%gw%res(j)%h = &
                    statesc%states(i)%h_groundwater(j)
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
        character(len=100) :: buffer
        integer, allocatable :: id_watershed(:)
        integer, allocatable :: id_downstream(:)

        call c_setlocale()

        allocate(id_watershed(self%nwatershed))
        allocate(id_downstream(self%nwatershed))
        id_watershed = 0
        id_downstream = 0

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        do i = 1, self%nwatershed
            read(iul, "(A)", iostat=ierr) buffer
            if (ierr > 0) then
                write(message, *) 'Error in reading "', &
                    trim(file), " line ", i + 1
                call fatal_error(error, trim(message))
                return
            else if (ierr < 0) then
                write(message, *) 'End of file "', file, " encountered"
                call fatal_error(error, trim(message))
                return
            endif
            read(buffer, *) id_watershed(i), id_downstream(i)
            self%watersheds(i)%id_watershed = id_watershed(i)
            self%watersheds(i)%iwatershed = i
            self%watersheds(i)%id_downstream = id_downstream(i)
        end do

        close(iul)
        deallocate(id_watershed)
        deallocate(id_downstream)
    end subroutine

    subroutine set_strahler_order(self)
        class(tree), intent(inout) :: self

        integer :: i, j
        integer :: jupstream, jsource
        integer :: id, id_us
        integer :: num_us
        integer :: order
        logical :: mask(self%nwatershed)

        integer, allocatable :: id_sources(:)
        integer, allocatable :: order_us(:)

        integer :: order_max

        associate(id_watershed => self%watersheds%id_watershed, &
            id_downstream => self%watersheds%id_downstream)
        ! Definition of downstream/upstream watersheds for each watershed
        jsource = 0
        do i = 1, self%nwatershed
            self%watersheds(i)%idownstream = &
                findloc(id_watershed, id_downstream(i), dim=1)
            mask = .false.
            do j = 1, self%nwatershed
                if (id_downstream(j) == id_watershed(i)) then
                    mask(j) = .true.
                endif
            enddo
            if (allocated(self%watersheds(i)%iupstream)) &
                deallocate(self%watersheds(i)%iupstream)
            allocate(self%watersheds(i)%iupstream(count(mask)))
            if (size(self%watersheds(i)%iupstream) == 0) then
                jsource = jsource + 1
                self%watersheds(i)%is_source = .true.
            else
                jupstream = 0
                do j = 1, self%nwatershed
                    if (id_downstream(j) == id_watershed(i)) then
                        jupstream = jupstream + 1
                        self%watersheds(i)%iupstream(jupstream) = j
                    endif
                enddo
            endif
        enddo
        ! Definition of the river sources
        allocate(id_sources(jsource))
        jsource = 0
        do i = 1, self%nwatershed
            if (self%watersheds(i)%is_source) then
                jsource = jsource + 1
                id_sources(jsource) = i
            endif
        enddo
        ! Definition of the Strahler order
        do i = 1, size(id_sources)
            id = id_sources(i)
            self%watersheds(id)%strahler_order = 1

            id = self%watersheds(id)%idownstream
            do while (id > 0)
                num_us = size(self%watersheds(id)%iupstream)
                if (num_us == 1) then
                    id_us = self%watersheds(id)%iupstream(1)
                    self%watersheds(id)%strahler_order = &
                        self%watersheds(id_us)%strahler_order
                else if (num_us > 1) then
                    allocate(order_us(num_us))
                    do j = 1, num_us
                        id_us = self%watersheds(id)%iupstream(j)
                        order_us(j) = self%watersheds(id_us)%strahler_order
                    enddo
                    order_max = maxval(order_us)
                    mask(:size(order_us)) = .false.
                    where(order_us == order_max) mask(:size(order_us)) = .true.
                    order = count(mask(:size(order_us)))
                    if (order == 1) then
                        self%watersheds(id)%strahler_order = order_max
                    else if (order > 1) then
                        self%watersheds(id)%strahler_order = order_max + 1
                    endif
                    deallocate(order_us)
                endif
                id = self%watersheds(id)%idownstream
            enddo
        enddo
        deallocate(id_sources)
        
        end associate
    end subroutine
end module mod_tree