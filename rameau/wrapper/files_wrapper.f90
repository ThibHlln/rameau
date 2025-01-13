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
module wrapper_files
    use iso_c_binding
    use mod_utils_strings
    use mod_files

    implicit none
  
    public

contains
  
    subroutine files_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(files), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine files_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine files_get_rainfall_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%rainfall)
    end subroutine

    subroutine files_get_rainfall(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%rainfall, val)
    end subroutine

    subroutine files_set_rainfall(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%rainfall)) deallocate(var%rainfall)
        allocate(character(l)::var%rainfall)
        call copy_string_ctof(val, var%rainfall)
    end subroutine

    subroutine files_get_pet_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%pet)
    end subroutine

    subroutine files_get_pet(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%pet, val)
    end subroutine

    subroutine files_set_pet(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%pet)) deallocate(var%pet)
        allocate(character(l)::var%pet)
        call copy_string_ctof(val, var%pet)
    end subroutine

    subroutine files_get_snow_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%snow)
    end subroutine

    subroutine files_get_snow(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%snow, val)
    end subroutine

    subroutine files_set_snow(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%snow)) deallocate(var%snow)
        allocate(character(l)::var%snow)
        call copy_string_ctof(val, var%snow)
    end subroutine

    subroutine files_get_temperature_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%temperature)
    end subroutine

    subroutine files_get_temperature(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%temperature, val)
    end subroutine

    subroutine files_set_temperature(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%temperature)) deallocate(var%temperature)
        allocate(character(l)::var%temperature)
        call copy_string_ctof(val, var%temperature)
    end subroutine

    subroutine files_get_tree_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%tree)
    end subroutine

    subroutine files_get_tree(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%tree, val)
    end subroutine

    subroutine files_set_tree(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%tree)) deallocate(var%tree)
        allocate(character(l)::var%tree)
        call copy_string_ctof(val, var%tree)
    end subroutine

    subroutine files_get_riverobs_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%riverobs)
    end subroutine

    subroutine files_get_riverobs(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%riverobs, val)
    end subroutine

    subroutine files_set_riverobs(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%riverobs)) deallocate(var%riverobs)
        allocate(character(l)::var%riverobs)
        call copy_string_ctof(val, var%riverobs)
    end subroutine

    subroutine files_get_riverpumping_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%riverpumping)
    end subroutine

    subroutine files_get_riverpumping(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%riverpumping, val)
    end subroutine

    subroutine files_set_riverpumping(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%riverpumping)) deallocate(var%riverpumping)
        allocate(character(l)::var%riverpumping)
        call copy_string_ctof(val, var%riverpumping)
    end subroutine

    subroutine files_get_groundwaterobs_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%groundwaterobs)
    end subroutine

    subroutine files_get_groundwaterobs(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%groundwaterobs, val)
    end subroutine

    subroutine files_set_groundwaterobs(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%groundwaterobs)) deallocate(var%groundwaterobs)
        allocate(character(l)::var%groundwaterobs)
        call copy_string_ctof(val, var%groundwaterobs)
    end subroutine

    subroutine files_get_groundwaterpumping_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%groundwaterpumping)
    end subroutine

    subroutine files_get_groundwaterpumping(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%groundwaterpumping, val)
    end subroutine

    subroutine files_set_groundwaterpumping(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%groundwaterpumping)) deallocate(var%groundwaterpumping)
        allocate(character(l)::var%groundwaterpumping)
        call copy_string_ctof(val, var%groundwaterpumping)
    end subroutine

    subroutine files_get_states_size(ptr, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: l

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        l = len(var%states)
    end subroutine

    subroutine files_get_states(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(out) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%states, val)
    end subroutine

    subroutine files_set_states(ptr, val, l) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: l
        character(c_char), intent(in) :: val(l + 1)

        type(files), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%states)) deallocate(var%states)
        allocate(character(l)::var%states)
        call copy_string_ctof(val, var%states)
    end subroutine
end module