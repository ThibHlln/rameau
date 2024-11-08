module mod_tree
    use serde_error

    use mod_io
    use mod_watershed
    use mod_states_collection
    use mod_c_interface, only: c_setlocale

    implicit none

    type, public :: tree
        integer :: nwatershed
        integer :: nconfl
        type(watershed), allocatable :: watersheds(:)
        integer :: ngw_reservoir
        integer :: nmax_conc
        integer :: nmax_prop
        integer :: ntab
    contains
        procedure :: read_tree_from_file
        procedure :: config_default_tree
        procedure :: config_tree_from_file
        procedure :: set_strahler_order
        procedure :: set_max_array_sizes
        procedure :: set_offset
        procedure :: set_nconfl
        procedure :: set_default_meteo
        procedure :: set_default_obslim
        procedure :: init_tree_parameters
        procedure :: init_river_delay_time
        procedure :: get_step_to_update
        procedure :: get_step_to_update_size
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

    subroutine get_step_to_update_size(self, id, ires)
        class(tree), intent(inout) :: self
        integer, intent(in) :: id
        integer, intent(out) :: ires

        integer :: i, j, ibas, n
        integer :: tmp(1)
        integer :: jbas, nupstream, nind, iup, idown
        integer, allocatable :: ind(:), ind2(:)
        integer, allocatable :: n_save(:)

        allocate(n_save(self%nwatershed))

        tmp = findloc(self%watersheds%id_watershed, id)
        ibas = tmp(1)

        allocate(ind(1))
        ind = ibas
        n = 0
        nupstream = 0
        nind = size(ind)
        ires = 0
        n_save = 0

        ! Loop over upstream watersheds
        do while (nind > 0)
            nind = 0
            do i = 1, size(ind)
                jbas = ind(i)

                nupstream = size(self%watersheds(jbas)%iupstream)
                nind = nind + nupstream

                idown = self%watersheds(jbas)%idownstream

                if ((jbas == ibas) .or. (idown == 0)) then
                    n = 1
                else
                    n = n_save(idown) * 2
                endif

                do j = 1, n
                    if (self%watersheds(jbas)%river%concentration%xrest /= 0.0) then
                        ires = ires + 1
                    endif

                    if (self%watersheds(jbas)%river%concentration%xrest /= 1.0) then
                        ires = ires + 1
                    endif
                enddo

                n_save(jbas) = n
            end do

            ! Update ind with upstream indices
            if (nind > 0) then
                allocate(ind2(nind))
                iup = 0

                do i = 1, size(ind)
                    jbas = ind(i)
                    nupstream = size(self%watersheds(jbas)%iupstream)
                    do j = 1, nupstream
                        iup = iup + 1
                        ind2(iup) = self%watersheds(jbas)%iupstream(j)
                    enddo
                enddo

                if (allocated(ind)) deallocate(ind)
                allocate(ind, source=ind2)
                ind = ind2
                deallocate(ind2)
            endif
        enddo
        self%ntab = maxval(n_save)
        deallocate(ind)

    end subroutine
    
    subroutine get_step_to_update(self, id, n2, res)
        ! Used for getting temporel sates to update
        ! for data assimilation 
        class(tree), intent(inout) :: self
        integer, intent(in) :: id
        integer, intent(in) :: n2
        integer, intent(out) :: res(n2, 2)

        integer :: i, j, u, v, n
        integer :: ires, jbas, iup, idown, ibas
        integer :: tmp(1)
        integer :: nupstream
        integer :: nind
        integer :: iprop
        integer, allocatable :: ind(:), ind2(:)
        integer, allocatable :: prop_save(:)
        integer, allocatable :: n_save(:)
        integer, allocatable :: itab(:, :, :)

        allocate(n_save(self%nwatershed))
        allocate(prop_save(self%ntab))
        allocate(itab(self%ntab, 2, self%nwatershed))
        prop_save = 0
        n_save = 0
        itab = 0

        tmp = findloc(self%watersheds%id_watershed, id)
        ibas = tmp(1)

        allocate(ind(1))
        ind = ibas
        ires = 0
        n = 0
        nupstream = 0
        nind = size(ind)

        do while (nind > 0)
            nind = 0
            do i = 1, size(ind)
                jbas = ind(i)

                nupstream = size(self%watersheds(jbas)%iupstream)
                nind = nind + nupstream

                if (allocated(prop_save)) deallocate(prop_save)

                idown = self%watersheds(jbas)%idownstream

                if ((jbas == ibas) .or. (idown == 0)) then
                    n = 1
                    allocate(prop_save(n))
                    prop_save = 0
                else
                    n = n_save(idown) * 2
                    allocate(prop_save(n))
                    do j = 1, n
                        u = ceiling(j / 2.)
                        v = 2 - modulo(j, 2)
                        prop_save(j) = itab(u, v, idown)
                    enddo
                endif

                n_save(jbas) = n

                do j = 1, n
                    if (self%watersheds(jbas)%river%concentration%xrest /= 0.0) then
                        ires = ires + 1
                        iprop = prop_save(j) + self%watersheds(jbas)%river%concentration%ifloor
                        res(ires, :) = [self%watersheds(jbas)%id_watershed, iprop]
                    endif

                    if (self%watersheds(jbas)%river%concentration%xrest /= 1.0) then
                        ires = ires + 1
                        iprop = prop_save(j) + self%watersheds(jbas)%river%concentration%iceiling
                        res(ires, :) = [self%watersheds(jbas)%id_watershed, iprop]
                    endif

                    itab(j, 1, jbas) = prop_save(j) + self%watersheds(jbas)%river%propagation%ifloor
                    itab(j, 2, jbas) = prop_save(j) + self%watersheds(jbas)%river%propagation%iceiling
                enddo
                deallocate(prop_save)
            end do

            ! Update ind with upstream indices
            if (nind > 0) then
                allocate(ind2(nind))
                iup = 0

                do i = 1, size(ind)
                    jbas = ind(i)
                    nupstream = size(self%watersheds(jbas)%iupstream)
                    do j = 1, nupstream
                        iup = iup + 1
                        ind2(iup) = self%watersheds(jbas)%iupstream(j)
                    enddo
                enddo

                if (allocated(ind)) deallocate(ind)
                allocate(ind, source=ind2)
                ind = ind2
                deallocate(ind2)
            endif
        enddo
        deallocate(ind)
    end subroutine

    subroutine set_offset(self)
        class(tree), intent(inout) :: self

        integer :: i, j
        logical, allocatable :: mask(:)
        logical, allocatable :: done(:)

        ! Define array used for strahler computation
        allocate(mask(self%nwatershed))
        mask = .false.
        
        allocate(done(self%nwatershed))
        done = .false.

        do i = 1, maxval(self%watersheds%strahler_order)
            mask = .false.
            where(self%watersheds%strahler_order == i) mask = .true.
            ! Watershed loop for a strahler order value
            do while (any(mask))
                do j = 1, self%nwatershed
                    ! Local run
                    if (mask(j)) then
                        ! Temporal loop
                        if (self%watersheds(j)%is_source) then
                            self%watersheds(j)%offset = max( &
                                self%watersheds(j)%river%concentration%iceiling, &
                                self%watersheds(j)%river%propagation%iceiling &
                            )
                            mask(j) = .false.
                            done(j) = .true.
                        else if (all(done(self%watersheds(j)%iupstream))) then
                            self%watersheds(j)%offset = max( &
                                self%watersheds(j)%river%concentration%iceiling, &
                                self%watersheds(j)%river%propagation%iceiling + &
                                maxval(self%watersheds(self%watersheds(j)%iupstream)%offset) &
                            )
                            mask(j) = .false.
                            done(j) = .true.
                        endif
                    endif
                enddo
            enddo
        enddo
    end subroutine

    subroutine set_max_array_sizes(self)
        class(tree), intent(inout) :: self

        integer :: i

        self%ngw_reservoir = 0

        do i = 1, self%nwatershed
            if (self%ngw_reservoir < size(self%watersheds(i)%gw%res)) then
                self%ngw_reservoir = size(self%watersheds(i)%gw%res)
            endif
        enddo

        self%nmax_conc = max(maxval(self%watersheds%river%concentration%iceiling), 2)
        self%nmax_prop = max(maxval(self%watersheds%river%propagation%iceiling), 2)
    end subroutine

    subroutine set_default_obslim(self)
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

    subroutine set_default_meteo(self)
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

    subroutine init_tree_parameters(self, deltat)
        class(tree), intent(inout) :: self
        integer, intent(in) :: deltat

        integer :: i, j

        call self%init_river_delay_time()

        do i = 1, self%nwatershed
            call self%watersheds(i)%pumping%river%halflife_fall%init(deltat)
            call self%watersheds(i)%pumping%river%halflife_rise%init(deltat)
            call self%watersheds(i)%pumping%gw%halflife_fall%init(deltat)
            call self%watersheds(i)%pumping%gw%halflife_rise%init(deltat)
            call self%watersheds(i)%transfer%halflife%init(deltat)
            call self%watersheds(i)%transfer%overflow%halflife%init(deltat, "nomonth")
            call self%watersheds(i)%snow%init(deltat)
            do j = 1, size(self%watersheds(i)%gw%res)
                call self%watersheds(i)%gw%res(j)%halflife%init(deltat)
                call self%watersheds(i)%gw%res(j)%overflow%halflife%init(deltat)
            enddo
        enddo
    end subroutine 

    subroutine init_river_delay_time(self)
        class(tree), intent(inout) :: self

        integer :: i

        do i = 1, self%nwatershed
            call self%watersheds(i)%river%concentration%init()
            call self%watersheds(i)%river%propagation%init()
        enddo
    end subroutine
end module mod_tree