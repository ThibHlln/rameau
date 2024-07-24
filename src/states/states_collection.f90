module mod_states_collection
    use stdlib_io, only: loadtxt
    use serde_error

    use mod_states
    use mod_io
    use mod_c_interface, only: c_setlocale

    implicit none
    
    type :: states_collection
        type(states), allocatable :: states(:)
        type(error_type), allocatable :: error
    contains
        procedure :: config_states_from_file
        procedure :: allocate_states
        procedure, private :: set_states_from_file
        procedure :: set_from_another_states
        procedure :: set_default_states
    end type

contains

    subroutine config_states_from_file(self, file, error)
        class(states_collection), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(error_type), allocatable, intent(out) :: error

        real, allocatable :: tmp(:, :)

        call c_setlocale()

        call loadtxt(file, tmp, skiprows=1)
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
    end subroutine

    subroutine set_from_another_states(self, in_states)
        class(states_collection), intent(inout) :: self
        type(states_collection), intent(inout) :: in_states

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
            !call array_transfer(this%h_groundwater, in_s%h_groundwater)
            call array_transfer(this%q_local, in_s%q_local)
            call array_transfer(this%q_outlet, in_s%q_outlet)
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

        if (size(tmp, dim=2) /= (9 + nres + nloc + nout)) then
            call fatal_error(error, "Not enough columns in model states file.")
            return
        endif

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