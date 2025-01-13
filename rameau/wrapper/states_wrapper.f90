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
module states_wrapper
    use iso_c_binding
    use mod_states

    implicit none
  
    public

contains
  
    subroutine states_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(states), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine states_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine states_set_float(ptr, val, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val
        integer(c_int), intent(in) :: id

        type(states), pointer :: var
        call c_f_pointer(ptr, var)

        if (id == 0) then
            var%h_thornthwaite = val
        else if (id == 1) then
            var%h_edijatno = val
        else if (id == 2) then
            var%h_transfer = val
        else if (id == 3) then
            var%h_snow = val
        else if (id == 4) then
            var%r_snow = val
        else if (id == 5) then
            var%h_pump_riv = val
        else if (id == 6) then
            var%h_pump_gw = val
        else if (id == 7) then
            var%gm_pump_riv = val
        else if (id == 8) then
            var%gm_pump_gw = val
        endif
    end subroutine

    subroutine states_get_float(ptr, val, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val
        integer(c_int), intent(in) :: id

        type(states), pointer :: var
        call c_f_pointer(ptr, var)

        if (id == 0) then
            val = var%h_thornthwaite
        else if (id == 1) then
            val = var%h_edijatno
        else if (id == 2) then
            val = var%h_transfer
        else if (id == 3) then
            val = var%h_snow
        else if (id == 4) then
            val = var%r_snow
        else if (id == 5) then
            val = var%h_pump_riv
        else if (id == 6) then
            val = var%h_pump_gw
        else if (id == 7) then
            val = var%gm_pump_riv
        else if (id == 8) then
            val = var%gm_pump_gw
        endif
    end subroutine

    subroutine states_get_array_size(ptr, id, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        integer(c_int), intent(out) :: d

        integer :: ds(1)
        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        if ((id == 0) .and. allocated(var%h_groundwater)) then
            ds = size(var%h_groundwater)
            d = ds(1)
        else if ((id == 1) .and. allocated(var%q_local)) then
            ds = size(var%q_local)
            d = ds(1)
        else if ((id == 2) .and. allocated(var%q_outlet)) then
            ds = size(var%q_outlet)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine states_get_array(ptr, val, id, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: id
        real(c_float), intent(out) :: val(d)

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        if ((id == 0) .and. allocated(var%h_groundwater)) then
            val = var%h_groundwater
        else if ((id == 1) .and. allocated(var%q_local)) then
            val = var%q_local
        else if ((id == 2) .and. allocated(var%q_outlet)) then
            val = var%q_outlet
        endif
    end subroutine
  
    subroutine states_set_array(ptr, val, id, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: id
        real(c_float), intent(in) :: val(d)

        type(states), pointer :: var
        call c_f_pointer(ptr, var)
        if (id == 0) then
            if (allocated(var%h_groundwater)) deallocate(var%h_groundwater)
            allocate(var%h_groundwater(d))
            var%h_groundwater = val
        else if (id == 1) then
            if (allocated(var%q_local)) deallocate(var%q_local)
            allocate(var%q_local(d))
            var%q_local = val
        else if (id == 2) then
            if (allocated(var%q_outlet)) deallocate(var%q_outlet)
            allocate(var%q_outlet(d))
            var%q_outlet = val
        endif
    end subroutine
end module