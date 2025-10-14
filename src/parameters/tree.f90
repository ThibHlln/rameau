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
module mod_tree
    use tomlf_error, only : toml_error, make_error

    use mod_io
    use mod_watershed
    use mod_states_collection
    use mod_c_interface, only: c_setlocale
    use mod_tree_sizes

    implicit none

    type, public :: tree
        integer :: nwatershed
        integer :: nconfl
        type(watershed), allocatable :: watersheds(:)
        type(tree_sizes) :: tsizes
        integer :: ntab
    contains
        procedure :: read_tree_from_file
        procedure :: config_default_tree
        procedure :: config_tree_from_file
        procedure :: set_strahler_order
        procedure :: set_max_array_sizes
        procedure :: set_nconfl
        procedure :: set_default_meteo
        procedure :: set_default_obslim
        procedure :: init_tree_parameters
        procedure :: set_area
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
        type(toml_error), allocatable, intent(out) :: error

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
        type(toml_error), allocatable, intent(out) :: error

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
        n = 1

        ! Loop over upstream watersheds
        do while (nind > 0)
            nind = 0
            do i = 1, size(ind)
                jbas = ind(i)

                nupstream = size(self%watersheds(jbas)%iupstream)
                nind = nind + nupstream

                if ((jbas /= ibas)) then
                    idown = self%watersheds(jbas)%idownstream
                    n = n_save(idown)
                endif

                do j = 1, n
                    if (self%watersheds(jbas)%river%concentration%xrest /= 0.0) then
                        ires = ires + 1
                    endif
                    ires = ires + 1
                enddo

                if (self%watersheds(jbas)%river%propagation%xrest /= 0.0)  then
                    n_save(jbas) = n * 2
                else
                    n_save(jbas) = n
                endif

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
        ! This subroutine is used for getting temporal states to update
        ! for data assimilation. It identifies the steps needed to update
        ! the state of the watershed with the given id.
        
        class(tree), intent(inout) :: self
        integer, intent(in) :: id
        integer, intent(in) :: n2
        real, intent(out) :: res(n2, 5)

        integer :: i, j, n
        integer :: ires, jbas, iup, idown, ibas
        integer :: tmp(1)
        integer :: nupstream
        integer :: nind
        integer :: iprop
        real :: my_cprop, my_itab
        integer, allocatable :: ind(:), ind2(:) ! Upstream indices
        integer, allocatable :: n_save(:)
        integer, allocatable :: itab(:, :)
        real, allocatable :: cprop(:, :)

        allocate(n_save(self%nwatershed))
        allocate(itab(self%ntab, self%nwatershed))
        allocate(cprop(self%ntab, self%nwatershed))

        n_save = 0
        itab = 0
        cprop = 1.0

        tmp = findloc(self%watersheds%id_watershed, id)
        ibas = tmp(1)

        allocate(ind(1))
        ind = ibas
        ires = 0
        n = 1
        idown = 1
        nupstream = 0
        nind = size(ind)
        res = 0

        ! While there are stil upstream watersheds
        do while (nind > 0)
            nind = 0
            do i = 1, size(ind)
                ! Current watershed
                jbas = ind(i)

                nupstream = size(self%watersheds(jbas)%iupstream)
                nind = nind + nupstream ! Number of upstream watersheds

                if (jbas /= ibas) then
                    idown = self%watersheds(jbas)%idownstream
                    n = n_save(idown)
                endif

                associate( &
                    jbas_conc => self%watersheds(jbas)%river%concentration, &
                    jbas_prop => self%watersheds(jbas)%river%propagation &
                )
                ! Loop over basins
                do j = 1, n
                    my_cprop = cprop(j, idown)
                    my_itab = real(itab(j, idown))
                    if (jbas_conc%xrest /= 0.0) then
                        ires = ires + 1
                        iprop = itab(j, idown) + jbas_conc%iceiling
                        res(ires, :) = [ &
                            real(self%watersheds(jbas)%id_watershed), &
                            real(iprop), &
                            cprop(j, idown) * jbas_conc%xrest, &
                            my_itab, &
                            my_cprop &
                        ]
                        my_cprop = -1.0
                        my_itab = -1.0
                    endif

                    ires = ires + 1
                    iprop = itab(j, idown) + jbas_conc%ifloor
                    res(ires, :) = [ &
                        real(self%watersheds(jbas)%id_watershed), &
                        real(iprop), &
                        cprop(j, idown) * (1 - jbas_conc%xrest), &
                        my_itab, &
                        my_cprop &
                    ]
                enddo

                ! Update itab for recursive search of propagation time.
                if (jbas_prop%xrest /= 0.0)  then
                    do j = 1, n
                        itab(j, jbas) = itab(j, idown) + jbas_prop%ifloor
                        itab(n + j, jbas) = itab(j, idown) + jbas_prop%iceiling
                        cprop(j, jbas) = cprop(j, idown) * (1 - jbas_prop%xrest)
                        cprop(n + j, jbas) = cprop(j, idown) * jbas_prop%xrest
                    enddo
                    n_save(jbas) = n * 2
                else
                    ! Means prop time is integer value and ifloor == iceiling
                    do j = 1, n
                        itab(j, jbas) = itab(j, idown) + jbas_prop%ifloor
                        cprop(j, jbas) = cprop(j, idown)
                    enddo
                    n_save(jbas) = n
                endif
                end associate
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

    subroutine set_max_array_sizes(self)
        class(tree), intent(inout) :: self

        integer :: i
        integer :: ngw, ninf, nconc, nprop

        ngw = 0
        ninf = 0

        do i = 1, self%nwatershed
            if (ngw < size(self%watersheds(i)%gw%res)) then
                ngw = size(self%watersheds(i)%gw%res)
            endif
        enddo

        ! For influences, all the watersheds have the same size
        if (allocated(self%watersheds(1)%influences%gwi)) then
            ninf = size(self%watersheds(1)%influences%gwi)
        endif

        nconc = max(maxval(self%watersheds%river%concentration%iceiling), 2)
        nprop = max(maxval(self%watersheds%river%propagation%iceiling), 2)

        call self%tsizes%init(ngw, nconc, nprop, ninf)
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
        type(toml_error), allocatable, intent(out) :: error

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
                call make_error(error, trim(message))
                return
            else if (ierr < 0) then
                write(message, *) 'End of file "', file, " encountered"
                call make_error(error, trim(message))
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

    subroutine init_tree_parameters(self, deltat, init_area)
        class(tree), intent(inout) :: self
        integer, intent(in) :: deltat
        logical, intent(in) :: init_area

        integer :: i, j

        associate(w => self%watersheds)

        call self%init_river_delay_time()

        do i = 1, self%nwatershed
            call w(i)%pumping%river%halflife_fall%init( &
                deltat, w(i)%unit_time_step &
            )
            call w(i)%pumping%river%halflife_rise%init( &
                deltat, w(i)%unit_time_step &
            )
            call w(i)%pumping%gw%halflife_fall%init( &
                deltat, w(i)%unit_time_step &
            )
            call w(i)%pumping%gw%halflife_rise%init( &
                deltat, w(i)%unit_time_step &
            )
            associate(g => w(i)%influences)
                if (allocated(g%gwi)) then
                    do j = 1, size(g%gwi)
                        call g%gwi(j)%halflife_fall%init( &
                            deltat, w(i)%unit_time_step &
                        )
                        call g%gwi(j)%halflife_rise%init( &
                            deltat, w(i)%unit_time_step &
                        )
                    enddo
                endif
            end associate
            call w(i)%transfer%halflife%init(deltat, w(i)%unit_time_step)
            call w(i)%transfer%overflow%halflife%init(deltat, .true.)
            call w(i)%snow%init(deltat)
            do j = 1, size(w(i)%gw%res)
                call w(i)%gw%res(j)%halflife%init(deltat, w(i)%unit_time_step)
                call w(i)%gw%res(j)%overflow%halflife%init( &
                    deltat, w(i)%unit_time_step &
                )
            enddo
        enddo

        if (init_area) then
            call self%set_area()
        endif
         
        end associate
    end subroutine 

    subroutine set_area(self)
        class(tree), intent(inout) :: self

        integer :: i, j
        logical, allocatable :: mask(:)
        logical, allocatable :: done(:)

        associate(w => self%watersheds)

        w%river%area_corr = w%river%area%value * w%correction%area%value

        ! Define array used for strahler computation
        if (allocated(mask)) deallocate(mask)
        allocate(mask(self%nwatershed))
        mask = .false.
        
        if (allocated(done)) deallocate(done)
        allocate(done(self%nwatershed))
        done = .false.

        do i = 1, maxval(w%strahler_order)
            mask = .false.
            where(w%strahler_order == i) mask = .true.
            ! Watershed loop for a strahler order value
            do while (any(mask))
                do j = 1, self%nwatershed
                    ! Local run
                    if (mask(j)) then
                        ! Temporal loop
                        if (w(j)%is_source) then
                            w(j)%river%area_cum = w(j)%river%area_corr
                            mask(j) = .false.
                            done(j) = .true.
                        else if (all(done(w(j)%iupstream))) then
                            w(j)%river%area_cum = sum( &
                                w(w(j)%iupstream)%river%area_cum &
                            ) + w(j)%river%area_corr
                            mask(j) = .false.
                            done(j) = .true.
                        endif
                    endif
                enddo
            enddo
        enddo
        end associate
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