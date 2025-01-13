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
module mod_states_collection
    use serde_error

    use mod_states
    use mod_io
    use mod_c_interface, only: c_setlocale

    implicit none
    
    type :: states_collection
        type(states), allocatable :: states(:)
        type(error_type), allocatable :: error
    contains
        procedure :: from_file
        procedure :: allocate_states
        procedure, private :: set_states_from_file
        procedure :: to_file
        procedure :: set_from_another_states
        procedure :: set_default_states
    end type

contains

    subroutine from_file(self, file, error)
        class(states_collection), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        real, allocatable :: tmp(:, :)
        
        character(len=19) :: buffer
        integer :: i
        integer :: iul
        integer :: iostat
        integer :: nwat, nres, nloc, nout, ncols

        call c_setlocale()

        call open_file(file, iul, 0, error)
        if (allocated(error)) return

        nwat = 0
        nres = 0
        nloc = 0
        nout = 0
        ncols = 0
        iostat = 0
        do while (iostat == 0)
            read(iul, '(A19, X)', advance='no', iostat=iostat) buffer
            if (index(buffer, "h_groundwater") /= 0) then
                nres = nres + 1
            else if (index(buffer, "q_local") /= 0) then
                nloc = nloc + 1
            else if (index( buffer, "q_outlet") /= 0) then
                nout = nout + 1
            endif
            ncols = ncols + 1
        enddo
        close(iul)

        call count_lines(file, nwat, 1, error)
        if (allocated(error)) return

        allocate(tmp(nwat, ncols))

        call open_file(file, iul, 1, error)
        if (allocated(error)) return

        do i = 1, nwat
            read(iul, *) tmp(i, :)
        enddo

        close(iul)

        call self%allocate_states(nwat, nres, nloc, nout)

        call self%set_states_from_file(tmp, error)
        if (allocated(error)) return
    end subroutine

    subroutine allocate_states(self, nwatershed, ngw_res, nq_local, nq_outlet)
        class(states_collection), intent(inout) :: self
        integer, intent(in) :: nwatershed
        integer, intent(in) :: ngw_res
        integer, intent(in) :: nq_local
        integer, intent(in) :: nq_outlet

        integer :: i

        if (allocated(self%states)) deallocate(self%states)
        allocate(self%states(nwatershed))
        do i = 1, nwatershed
            call self%states(i)%allocate(ngw_res, nq_local, nq_outlet)
        enddo
        call self%set_default_states()
    end subroutine

    subroutine set_states_from_file(self, tmp, error)
        class(states_collection), intent(inout) :: self
        real, intent(in) :: tmp(:, :)
        type(error_type), allocatable, intent(out) :: error

        integer :: i, j
        integer :: n1, n2
        integer :: nwat, nres, nloc, nout

        nwat = size(self%states)
        nres = size(self%states(1)%h_groundwater)
        nloc = size(self%states(1)%q_local)
        nout = size(self%states(1)%q_outlet)
        
        self%states%h_thornthwaite = tmp(:, 2) ! start from 2 to avoid id
        self%states%h_edijatno = tmp(:, 3)
        self%states%h_transfer = tmp(:, 4)
        self%states%h_snow = tmp(:, 5)
        self%states%r_snow = tmp(:, 6)
        self%states%h_pump_riv = tmp(:, 7)
        self%states%h_pump_gw = tmp(:, 8)
        self%states%gm_pump_riv = tmp(:, 9)
        self%states%gm_pump_gw = tmp(:, 10)
        do i = 1, nwat
            n1 = 11
            n2 = n1 + nres - 1
            self%states(i)%h_groundwater = tmp(i, n1:n2)
            n1 = n2 + 1
            n2 = n1 + nloc - 1
            self%states(i)%q_local = tmp(i, n1:n2)
            n1 = n2 + 1
            n2 = n1 + nout - 1
            self%states(i)%q_outlet = tmp(i, n1:n2)
        enddo
    end subroutine

    subroutine to_file(self, name, ids)
        class(states_collection), intent(inout) :: self
        character(len=*), intent(in) :: name
        integer, intent(in) :: ids(:)

        character(len=100), allocatable :: header(:)
        character(len=64) :: fmt
        integer :: i, j
        integer :: nwatershed, ngw_res
        integer :: nloc, nout
        integer :: n, n1, n2
        integer :: ierr, iul
        real, allocatable :: record(:)

        nwatershed = size(self%states)

        open(action='write', file=trim(name), iostat=ierr, newunit=iul)

        n = 9
        nwatershed = size(self%states)
        ngw_res = maxval([(size(self%states(i)%h_groundwater), i=1, nwatershed)])
        nloc = maxval([(size(self%states(i)%q_local), i=1, nwatershed)])
        nout = maxval([(size(self%states(i)%q_outlet), i=1, nwatershed)])
        n1 = n + ngw_res
        n2 = n1 + nloc

        allocate(header(n + 1 + ngw_res + nloc + nout))
        allocate(record(n + ngw_res + nloc + nout))

        header(1) = "ID"
        header(2) = "h_thornthwaite"
        header(3) = 'h_progressive'
        header(4) = 'h_transfer'
        header(5) = 'h_snow'
        header(6) = 'r_snow'
        header(7) = 'h_pump_riv'
        header(8) = 'h_pump_gw'
        header(9) = 'gm_pump_riv'
        header(10) = 'gm_pump_gw'

        do i = 1, ngw_res
            write(header(n + 1 + i), '(A, I0)') 'h_groundwater.', i
        enddo

        do i = 1, nloc
            write(header(n1 + 1 + i), '(A, I0)') 'q_local.', i
        enddo

        do i = 1, nout
            write(header(n2 + 1 + i), '(A, I0)') 'q_outlet.', i
        enddo
        
        write(fmt, '("(", I0, "(A19, ", A, "), A19)")') &
            size(header) - 1, '" "'
        write(iul, trim(fmt)) (trim(header(j)), j = 1, size(header))

        write(fmt, '("(I19, ", A, ", " I0, "(F19.5, ", A, "), F19.5)")') &
            '" "', size(record) - 1, '" "'
        
        do i = 1, nwatershed
            record = 0.0
            record(1) = self%states(i)%h_thornthwaite
            record(2) = self%states(i)%h_edijatno
            record(3) = self%states(i)%h_transfer
            record(4) = self%states(i)%h_snow
            record(5) = self%states(i)%r_snow
            record(6) = self%states(i)%h_pump_riv
            record(7) = self%states(i)%h_pump_gw
            record(8) = self%states(i)%gm_pump_riv
            record(9) = self%states(i)%gm_pump_gw
            do j = 1, size(self%states(i)%h_groundwater)
                record(n + j) = self%states(i)%h_groundwater(j)
            enddo
            do j = 1, size(self%states(i)%q_local)
                record(n1 + j) = self%states(i)%q_local(j)
            enddo
            do j = 1, size(self%states(i)%q_outlet)
                record(n2 + j) = self%states(i)%q_outlet(j)
            enddo
            write(iul, trim(fmt)) ids(i), record
        enddo

        close(iul)
    end subroutine

    subroutine set_from_another_states(self, in_states)
        ! States => states
        class(states_collection), intent(inout) :: self
        type(states_collection), intent(in) :: in_states

        integer :: i
        integer :: n

        self%states%h_thornthwaite = in_states%states%h_thornthwaite
        self%states%h_edijatno = in_states%states%h_edijatno
        self%states%h_transfer = in_states%states%h_transfer
        self%states%h_snow = in_states%states%h_snow
        self%states%r_snow = in_states%states%r_snow
        self%states%h_pump_riv = in_states%states%h_pump_riv
        self%states%h_pump_gw = in_states%states%h_pump_gw
        self%states%gm_pump_riv = in_states%states%gm_pump_riv
        self%states%gm_pump_gw = in_states%states%gm_pump_gw
        do i = 1, size(self%states)
            associate(this => self%states(i), in_s => in_states%states(i))
            call array_transfer(in_s%h_groundwater, this%h_groundwater)
            call array_transfer(in_s%q_local, this%q_local)
            call array_transfer(in_s%q_outlet, this%q_outlet)
            end associate
        enddo
    end subroutine

    subroutine array_transfer(in, out)
        real, intent(in) :: in(:)
        real, intent(out) :: out(:)

        integer :: n1
        integer :: n2

        n1 = size(out)
        n2 = size(in)
        if (n1 < n2) then
            out = in(n2-n1+1:)
        else if (n1 > n2) then
            out(n1-n2+1:) = in
        else
            out = in
        endif
    end subroutine

    subroutine set_default_states(self)
        class(states_collection), intent(inout) :: self

        integer :: i, j

        self%states%h_thornthwaite = 0.0
        self%states%h_edijatno = 0.0
        self%states%h_transfer = 0.0
        self%states%h_snow = 0.0
        self%states%r_snow = 0.0
        self%states%h_pump_gw = 0.0
        self%states%h_pump_riv = 0.0
        self%states%gm_pump_gw = 0.0
        self%states%gm_pump_riv = 0.0
        do i = 1, size(self%states)
            self%states(i)%h_groundwater = 0.0
            self%states(i)%q_local = 0.0
            self%states(i)%q_outlet = 0.0
        enddo
    end subroutine
end module