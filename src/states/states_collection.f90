module mod_states_collection
    use stdlib_io, only: loadtxt
    use serde_error

    use mod_states
    use mod_io
    use mod_c_interface, only: c_setlocale

    implicit none
    
    type :: states_collection
        type(states), allocatable :: states(:)
    contains
        procedure :: config_states_from_file
        procedure :: allocate_states
        procedure, private :: set_states_from_file
        procedure :: set_default_states
    end type

contains

    subroutine config_states_from_file(self, file)
        class(states_collection), intent(inout) :: self
        character(len=*), intent(in) :: file

        real, allocatable :: tmp(:, :)

        call c_setlocale()

        call loadtxt(file, tmp, skiprows=1)
        call self%allocate_states(size(tmp, dim=1), size(tmp, dim=2) - 1) ! -1 to skip id
        call self%set_states_from_file(tmp)
    end subroutine

    subroutine allocate_states(self, nwatershed, ngw_res)
        class(states_collection), intent(inout) :: self
        integer, intent(in) :: nwatershed
        integer, intent(in) :: ngw_res

        integer :: i

        if (allocated(self%states)) deallocate(self%states)
        allocate(self%states(nwatershed))
        do i = 1, nwatershed
            call self%states(i)%allocate_gw(ngw_res)
        enddo
    end subroutine

    subroutine set_states_from_file(self, tmp)
        class(states_collection), intent(inout) :: self
        real, intent(in) :: tmp(:, :)

        integer :: i, j

        self%states%h_thornthwaite = tmp(:, 2) ! start from 2 to avoid id
        self%states%h_edijatno = tmp(:, 3)
        self%states%h_transfer = tmp(:, 4)
        self%states%h_snow = tmp(:, 5)
        self%states%r_snow = tmp(:, 6)
        self%states%h_pump_riv = tmp(:, 7)
        self%states%h_pump_gw = tmp(:, 8)
        self%states%gm_pump_riv = tmp(:, 9)
        self%states%gm_pump_gw = tmp(:, 10)
        do i = 1, size(self%states)
            do j = 1, size(self%states(i)%h_groundwater)
                self%states(i)%h_groundwater(j) = tmp(i, 10 + j)
            enddo
        enddo
    end subroutine

    subroutine set_default_states(self, nwatershed, ngw_res)
        class(states_collection), intent(inout) :: self
        integer, intent(in) :: nwatershed
        integer, intent(in) :: ngw_res

        integer :: i, j

        call self%allocate_states(nwatershed, ngw_res)

        self%states%h_thornthwaite = 0.0
        self%states%h_edijatno = 0.0
        self%states%h_transfer = 0.0
        self%states%h_snow = 0.0
        self%states%r_snow = 0.0
        self%states%h_pump_gw = 0.0
        self%states%h_pump_riv = 0.0
        self%states%gm_pump_gw = 0.0
        self%states%gm_pump_riv = 0.0
        do i = 1, nwatershed
            do j = 1, ngw_res
                self%states(i)%h_groundwater(j) = 0.0
            enddo
        enddo
    end subroutine
end module