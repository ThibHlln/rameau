module mod_tree
    use iso_fortran_env, only : stderr => error_unit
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
        character(len=:), allocatable :: file
        integer :: nbasin
        integer :: nconfl
        type(basin), allocatable :: basins(:)
        integer :: ngw_reservoir = 0
    contains
        procedure :: init => initialize
        procedure :: config
        procedure :: set_ngw_reservoir
        procedure :: read_tree
        procedure :: set_strahler_order
        procedure :: allocate
        procedure :: deallocate
    end type

contains
    subroutine initialize(self, file, error)
        class(tree), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        self%file = file
        call count_lines(self%file, self%nbasin, 1, error)
        if (allocated(error)) return
        if (allocated(self%basins)) deallocate(self%basins)
        allocate(self%basins(self%nbasin))
    end subroutine initialize

    subroutine allocate(self)
        class(tree), intent(inout) :: self
        allocate(names_basin(self%nbasin))
        allocate(id_basin(self%nbasin))
        allocate(id_downstream(self%nbasin))
        allocate(iconfl(self%nbasin))
    end subroutine allocate

    subroutine deallocate(self)
        class(tree), intent(inout) :: self
        deallocate(names_basin)
        deallocate(id_basin)
        deallocate(id_downstream)
        deallocate(iconfl)
    end subroutine deallocate

    subroutine config(self, error)
        class(tree), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error
        call self%allocate()
        call self%read_tree(error)
        if (allocated(error)) return
        call self%set_strahler_order()
        call self%deallocate()
    end subroutine config

    subroutine set_ngw_reservoir(self)
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, size(self%basins)
            if (self%ngw_reservoir < size(self%basins(i)%gw%res)) then
                self%ngw_reservoir = size(self%basins(i)%gw%res)
            endif
        enddo
    end subroutine set_ngw_reservoir

    subroutine read_tree(self, error)
        class(tree), intent(inout) :: self
        type(error_type), allocatable, intent(out) :: error

        integer :: ierr
        integer :: i
        integer :: iul
        logical, allocatable :: mask(:)
        character(len=1024) :: message

        call open_file(self%file, iul, 1, error)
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
                write(message, *) 'Error: Reading "', self%file, " line ", i + 1
                call fatal_error(error, trim(message))
                return
            else if (ierr < 0) then
                write(message, *) 'Error: End of file "', self%file, " encountered"
                call fatal_error(error, trim(message))
                return
            endif
        end do

        close(iul)

        allocate(mask(self%nbasin))
        mask(:) = .false.
        where(iconfl(:) == 1) mask(:) = .true.
        self%nconfl = count(mask)
        deallocate(mask)
    end subroutine read_tree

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