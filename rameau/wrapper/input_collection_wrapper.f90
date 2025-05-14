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
module wrapper_input_collection
    use iso_c_binding
    use mod_input_collection, only : input_collection

    implicit none

contains

    subroutine input_collection_read_data_from_files(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_collection), pointer :: val

        call c_f_pointer(ptr, val)

        call val%allocate_all_meteo_inputs()

        call val%read_meteo_from_files(val%filenames, val%error)
        if (allocated(val%error)) return
        call val%read_observation_from_files(val%filenames, val%error)
        if (allocated(val%error)) return
    end subroutine
end module