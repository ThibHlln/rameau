module mod_basin_tree
    use iso_fortran_env, only : stderr => error_unit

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
    integer, allocatable :: iobs_river(:)
        !! 1 if river observations are available, 0 otherwise

    type, public :: BasinTree
        character(len=:), allocatable :: file
        integer :: nbasin
            !! Total number of basin including confluence
        integer :: nconfl
            !! Total number of confluences
        type(Basin), allocatable :: basins(:)
    contains
        procedure :: initialize
        procedure :: config_basin
        procedure, private :: read_tree
        procedure, private :: set_strahler_order
    end type

contains
    subroutine initialize(self, file)
        class(BasinTree), intent(inout) :: self
        character(len=*), intent(in) :: file

        self%file = file
        call count_lines(self%file, self%nbasin, skiprows=1)
        allocate(self%basins(self%nbasin))
    end subroutine initialize

    subroutine config_basin(self)
        class(BasinTree), intent(inout) :: self

        allocate(id_basin(self%nbasin))
        allocate(id_downstream(self%nbasin))
        allocate(iconfl(self%nbasin))
        allocate(iobs_river(self%nbasin))

        call self%read_tree()
        call self%set_strahler_order()

        deallocate(id_basin)
        deallocate(id_downstream)
        deallocate(iconfl)
        deallocate(iobs_river)
    end subroutine config_basin

    subroutine read_tree(self)
        class(BasinTree), intent(inout) :: self

        integer :: ierr
        integer :: i
        integer :: iul
        logical, allocatable :: mask(:)
        character(len=1024), allocatable :: names_basin(:)

        allocate(names_basin(self%nbasin))

        call open_file(self%file, iul, 1)
        do i=1, self%nbasin
            read(iul, *, iostat=ierr) id_basin(i), id_downstream(i), &
                iconfl(i), iobs_river(i), names_basin(i)
            self%basins(i)%name = trim(names_basin(i))
            self%basins(i)%id_basin = id_basin(i)
            if (iconfl(i) /= 0) then
                self%basins(i)%is_confluence = .true.
            endif
            if (ierr > 0) then
                write(stderr, *) 'Error: Reading "', self%file, " line ", i + 1
                error stop
            else if (ierr < 0) then
                write(stderr, *) 'Error: End of file "', self%file, " encountered"
                error stop
            endif
        end do

        close(iul)

        allocate(mask(self%nbasin))
        mask(:) = .false.
        where(iconfl(:) == 1) mask(:) = .true.
        self%nconfl = count(mask)
        deallocate(mask)
        deallocate(names_basin)
    end subroutine read_tree

    subroutine set_strahler_order(self)
        class(BasinTree), intent(inout) :: self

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

end module mod_basin_tree