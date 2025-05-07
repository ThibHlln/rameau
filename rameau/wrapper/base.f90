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
    use mod_correction, only: correction

    implicit none
  
    public

    type :: ptr_sim
        class(simulation), allocatable :: ptr
    end type

contains

    subroutine wrapper_allocate_pointer(ptr, ptr_id)
        class(*), pointer, intent(inout) :: ptr
        integer(c_int), intent(in) :: ptr_id

        select case(ptr_id)
        case(0)
            allocate(ptr_sim::ptr)
            select type (ptr)
            type is (ptr_sim)
                allocate(simulation::ptr%ptr)
            end select
        case(1)
            allocate(ptr_sim::ptr)
            select type (ptr)
            type is (ptr_sim)
                allocate(opti_simulation::ptr%ptr)
            end select
        case(2)
            allocate(ptr_sim::ptr)
            select type (ptr)
            type is (ptr_sim)
                allocate(forecast_simulation::ptr%ptr)
            end select
        case(3)
            allocate(parameter::ptr)
        case(4)
            allocate(correction::ptr)
        end select
    end subroutine
  
    subroutine wrapper_alloc(ptr, ptr_id) bind(c)
        type(c_ptr), intent(out) :: ptr
        integer(c_int), intent(in) :: ptr_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)

        select type(var)
        type is (ptr_sim)
            ptr = c_loc(var)
        type is (parameter)
            ptr = c_loc(var)
        type is (correction)
            ptr = c_loc(var)
        end select
    end subroutine

    subroutine wrapper_dealloc(ptr, ptr_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (ptr_sim)
            call c_f_pointer(ptr, var)
            deallocate(var%ptr)
        type is (parameter)
            call c_f_pointer(ptr, var)
        type is (correction)
            call c_f_pointer(ptr, var)
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_float(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        real(c_float), intent(in) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%value = val
            case(1)
                var%lower = val
            case(2)
                var%upper = val
            end select
        end select
    end subroutine

    subroutine wrapper_get_float(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        real(c_float), intent(out) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%value
            case(1)
                val = var%lower
            case(2)
                val = var%upper
            end select
        end select
    end subroutine

    subroutine wrapper_set_int(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%sameas = val
            end select
        end select
    end subroutine

    subroutine wrapper_get_int(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(out) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%sameas
            end select
        end select
    end subroutine

    subroutine wrapper_set_bool(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        logical(c_bool), intent(in) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%opti = val
            end select
        end select
    end subroutine

    subroutine wrapper_get_bool(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        logical(c_bool), intent(out) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%opti
            end select
        end select
    end subroutine

    subroutine wrapper_set_derived_type(ptr, ptr_id, val, val_ptr_id, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        type(c_ptr), intent(in) :: val
        integer(c_int), intent(in) :: val_ptr_id
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var
        class(*), pointer :: var_val

        call wrapper_allocate_pointer(var, ptr_id)
        call wrapper_allocate_pointer(var_val, val_ptr_id)

        select type(var)
        type is (correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%area = var_val
                case(1)
                    var%pet = var_val
                case(2)
                    var%rainfall = var_val
                end select
            end select
        end select
    end subroutine

    subroutine wrapper_get_derived_type(ptr, ptr_id, val, val_ptr_id, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        type(c_ptr), intent(out) :: val
        integer(c_int), intent(in) :: val_ptr_id
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var
        class(*), pointer :: var_val

        call wrapper_allocate_pointer(var, ptr_id)
        call wrapper_allocate_pointer(var_val, val_ptr_id)

        select type(var)
        type is (correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%area
                case(1)
                    var_val => var%pet
                case(2)
                    var_val => var%rainfall
                end select
                val = c_loc(var_val)
            end select
        end select
    end subroutine
end module