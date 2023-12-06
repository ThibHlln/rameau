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
        procedure :: set_obslim
        procedure :: get_states
        procedure :: set_states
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

    subroutine set_obslim(self)
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, self%nbasin
            if (.not. allocated(self%basins(i)%river%obslim)) then
                allocate(self%basins(i)%river%obslim(2))
                self%basins(i)%river%obslim(:) = [0.0, 0.0]
            endif
            if (.not. allocated(self%basins(i)%gw%obslim)) then
                allocate(self%basins(i)%gw%obslim(2))
                self%basins(i)%gw%obslim(:) = [0.0, 0.0]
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
                write(message, *) 'Error in reading "', trim(file), " line ", i + 1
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
end module mod_tree