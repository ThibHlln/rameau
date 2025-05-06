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
module wrapper_base
    use iso_c_binding
    use mod_simulation, only: simulation
    use mod_opti_simulation, only: opti_simulation
    use mod_forecast_simulation, only: forecast_simulation
    use mod_parameter, only: parameter

    implicit none
  
    public

    type :: ptr_sim
        class(simulation), allocatable :: ptr
    end type

contains

    subroutine wrapper_allocate_pointer(var, id)
        class(*), pointer, intent(inout) :: var
        integer(c_int), intent(in) :: id

        select case(id)
        case(0)
            allocate(ptr_sim::var)
            select type (var)
            type is (ptr_sim)
                allocate(simulation::var%ptr)
            end select
        case(1)
            allocate(ptr_sim::var)
            select type (var)
            type is (ptr_sim)
                allocate(opti_simulation::var%ptr)
            end select
        case(2)
            allocate(ptr_sim::var)
            select type (var)
            type is (ptr_sim)
                allocate(forecast_simulation::var%ptr)
            end select
        case(3)
            allocate(parameter::var)
        end select
    end subroutine
  
    subroutine wrapper_alloc(ptr, id) bind(c)
        type(c_ptr), intent(out) :: ptr
        integer(c_int), intent(in) :: id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (ptr_sim)
            ptr = c_loc(var)
        type is (parameter)
            ptr = c_loc(var)
        end select
    end subroutine

    subroutine wrapper_dealloc(ptr, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (ptr_sim)
            call c_f_pointer(ptr, var)
            deallocate(var%ptr)
        type is (parameter)
            call c_f_pointer(ptr, var)
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_float(ptr, id, val, id2) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        real(c_float), intent(in) :: val
        integer(c_int), intent(in) :: id2

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(id2)
            case(0)
                var%value = val
            case(1)
                var%lower = val
            case(2)
                var%upper = val
            end select
        end select
    end subroutine

    subroutine wrapper_get_float(ptr, id, val, id2) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        real(c_float), intent(out) :: val
        integer(c_int), intent(in) :: id2

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(id2)
            case(0)
                val = var%value
            case(1)
                val = var%lower
            case(2)
                val = var%upper
            end select
        end select
    end subroutine

    subroutine wrapper_set_int(ptr, id, val, id2) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        integer(c_int), intent(in) :: val
        integer(c_int), intent(in) :: id2

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(id2)
            case(0)
                var%sameas = val
            end select
        end select
    end subroutine

    subroutine wrapper_get_int(ptr, id, val, id2) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        integer(c_int), intent(out) :: val
        integer(c_int), intent(in) :: id2

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(id2)
            case(0)
                val = var%sameas
            end select
        end select
    end subroutine

    subroutine wrapper_set_bool(ptr, id, val, id2) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        logical(c_bool), intent(in) :: val
        integer(c_int), intent(in) :: id2

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(id2)
            case(0)
                var%opti = val
            end select
        end select
    end subroutine

    subroutine wrapper_get_bool(ptr, id, val, id2) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: id
        logical(c_bool), intent(out) :: val
        integer(c_int), intent(in) :: id2

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(id2)
            case(0)
                val = var%opti
            end select
        end select
    end subroutine
end module