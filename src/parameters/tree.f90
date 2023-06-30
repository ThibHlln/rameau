module mod_tree
    use serde_error

    use mod_io
    use mod_basin

    implicit none

    private

    integer, allocatable :: id_basin(:)
        !! Id of each basin
    integer, allocatable :: id_downstream(:)
        !! Downstream basins connected to the basin
    integer, allocatable :: iconfl(:)
        !! 1 if the basin is a confluence, 0 otherwise
    character(len=1024), allocatable :: names_basin(:)

    type, public :: tree
        integer :: nbasin
        integer :: nconfl
        type(basin), allocatable :: basins(:)
        integer :: ngw_reservoir = 0
    contains
        procedure :: allocate
        procedure :: deallocate
        procedure :: set_nbasin_from_file
        procedure :: set_nconfl
        procedure :: read_tree_from_file
        procedure :: config_from_file
        procedure :: set_strahler_order
        procedure :: set_ngw_reservoir
        procedure :: get_basin_states
        procedure :: set_basin_states
    end type

contains
    subroutine allocate(self)
        class(tree), intent(inout) :: self
        allocate(names_basin(self%nbasin))
        allocate(id_basin(self%nbasin))
        allocate(id_downstream(self%nbasin))
        allocate(iconfl(self%nbasin))
        names_basin(:) = ''
        id_basin(:) = 0
        id_downstream(:) = 0
        iconfl(:) = 0
    end subroutine allocate

    subroutine deallocate(self)
        class(tree), intent(inout) :: self
        deallocate(names_basin)
        deallocate(id_basin)
        deallocate(id_downstream)
        deallocate(iconfl)
    end subroutine deallocate

    subroutine config_from_file(self, file, error)
        class(tree), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        call self%set_nbasin_from_file(file, error)
        if (allocated(error)) return

        call self%allocate()

        if (allocated(self%basins)) deallocate(self%basins)
        allocate(self%basins(self%nbasin))

        call self%read_tree_from_file(file, error)
        if (allocated(error)) return

        call self%set_nconfl()

        call self%set_strahler_order()

        call self%deallocate()
    end subroutine config_from_file

    subroutine set_nbasin_from_file(self, file, error)
        class(tree), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        call count_lines(file, self%nbasin, 1, error)
        if (allocated(error)) return
    end subroutine set_nbasin_from_file

    subroutine set_nconfl(self)
        class(tree), intent(inout) :: self
        logical, allocatable :: mask(:)

        allocate(mask(self%nbasin))
        mask(:) = .false.
        where(iconfl(:) == 1) mask(:) = .true.
        self%nconfl = count(mask)
        deallocate(mask)
    end subroutine set_nconfl

    subroutine set_ngw_reservoir(self)
        ! Set the maximum number of gw reservoirs among all the basins
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, size(self%basins)
            if (self%ngw_reservoir < size(self%basins(i)%gw%res)) then
                self%ngw_reservoir = size(self%basins(i)%gw%res)
            endif
        enddo
    end subroutine set_ngw_reservoir

    subroutine get_basin_states(self, states)
        class(tree), intent(inout) :: self
        real, intent(out) :: states(:, :)

        integer :: i, j

        do i=1, self%nbasin
            states(i, 1) = self%basins(i)%snow%h
            states(i, 2) = self%basins(i)%snow%r
            states(i, 3) = self%basins(i)%thornthwaite%sw
            states(i, 4) = self%basins(i)%edijatno%sw
            states(i, 5) = self%basins(i)%transfer%h
            do j=1, self%ngw_reservoir
                if (j <= size(self%basins(i)%gw%res)) then
                    states(i, 5 + j) = self%basins(i)%gw%res(j)%h
                else
                    states(i, 5 + 1) = 0.0
                endif
            enddo
        enddo
    end subroutine get_basin_states

    subroutine set_basin_states(self, states)
        class(tree), intent(inout) :: self
        real, intent(in) :: states(:, :)

        integer :: i, j

        do i=1, self%nbasin
            self%basins(i)%snow%h = states(i, 1)
            self%basins(i)%snow%r = states(i, 2)
            self%basins(i)%thornthwaite%sw = states(i, 3)
            self%basins(i)%edijatno%sw = states(i, 4)
            self%basins(i)%transfer%h = states(i, 5)
            do j=1, self%ngw_reservoir
                if (j <= size(self%basins(i)%gw%res)) then
                    self%basins(i)%gw%res(j)%h = states(i, 5 + j)
                endif
            enddo
        enddo
    end subroutine set_basin_states

    subroutine read_tree_from_file(self, file, error)
        class(tree), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        integer :: ierr
        integer :: i
        integer :: iul
        character(len=1024) :: message

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        do i=1, self%nbasin
            read(iul, *, iostat=ierr) id_basin(i), id_downstream(i), &
                iconfl(i), names_basin(i)
            self%basins(i)%name = trim(names_basin(i))
            self%basins(i)%id_basin = id_basin(i)
            self%basins(i)%ibasin = i
            if (iconfl(i) /= 0) then
                self%basins(i)%is_confluence = .true.
            endif
            if (ierr > 0) then
                write(message, *) 'Error: Reading "', file, " line ", i + 1
                call fatal_error(error, trim(message))
                return
            else if (ierr < 0) then
                write(message, *) 'Error: End of file "', file, " encountered"
                call fatal_error(error, trim(message))
                return
            endif
        end do

        close(iul)
    end subroutine read_tree_from_file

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

        ! Definition of downstream/upstream basins for each basin
        jsource = 0
        do i = 1, self%nbasin
            self%basins(i)%idownstream = findloc(id_basin(:), id_downstream(i), 1)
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
    end subroutine set_strahler_order

end module mod_tree