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
module wrapper_forecast
    use stdlib_kinds, only: i8 => int64
    use iso_c_binding
    use datetime_module
    use mod_forecast_settings, only : forecast_settings
    use mod_utils_strings
    use mod_input_collection

    implicit none

contains
  
    subroutine forecast_settings_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast_settings), pointer :: var
        allocate(var)
        var%forecast = .false.
        ptr = c_loc(var)
    end subroutine
  
    subroutine forecast_settings_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_settings), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine forecast_settings_set_emission_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_settings), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%emission_date%init(var1)
    end subroutine

    subroutine forecast_settings_get_emission_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_settings), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%emission_date%date)
    end subroutine

    subroutine forecast_settings_set_pumping_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_settings), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%pumping_date%init(var1)
    end subroutine

    subroutine forecast_settings_get_pumping_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_settings), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%pumping_date%date)
    end subroutine

    subroutine forecast_settings_set_scope(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(forecast_settings), pointer :: var
        call c_f_pointer(ptr, var)

        call var%scope%init_from_sec(val)
    end subroutine
    
    subroutine forecast_settings_get_scope(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(forecast_settings), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%scope%delta_sec
    end subroutine

    subroutine forecast_settings_get_year_members_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) then
            d = size(var%year_members)
        else
            d = 0
        endif
    end subroutine

    subroutine forecast_settings_get_year_members(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) then
            val(:) = var%year_members
        endif
    end subroutine

    subroutine forecast_settings_set_year_members(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) deallocate(var%year_members)
        allocate(var%year_members(d))
        var%year_members(:) = val(:)
    end subroutine

    subroutine forecast_settings_get_quantiles_output(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        val = var%quantiles_output
    end subroutine

    subroutine forecast_settings_set_quantiles_output(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        var%quantiles_output = val
    end subroutine

    subroutine forecast_settings_get_norain(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        val = var%norain
    end subroutine

    subroutine forecast_settings_set_norain(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        var%norain = val 
    end subroutine

    subroutine forecast_settings_get_quantiles_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%quantiles)) then
            d = size(var%quantiles)
        else
            d = 0
        endif
    end subroutine

    subroutine forecast_settings_get_quantiles(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%quantiles)) then
            val(:) = var%quantiles
        endif
    end subroutine

    subroutine forecast_settings_set_quantiles(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%quantiles)) deallocate(var%quantiles)
        allocate(var%quantiles(d))
        var%quantiles(:) = val(:)
    end subroutine

    subroutine forecast_settings_set_correction(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(c_char), intent(in) :: val(d + 1)

        type(forecast_settings), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%correction)) deallocate(var%correction)
        allocate(character(d)::var%correction)
        call copy_string_ctof(val, var%correction)
    end subroutine

    subroutine forecast_settings_get_correction_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(forecast_settings), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%correction)
    end subroutine

    subroutine forecast_settings_get_correction(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(forecast_settings), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%correction, val)
    end subroutine

end module