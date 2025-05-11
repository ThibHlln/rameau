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
module groundwater_wrapper
    use iso_c_binding
    use mod_groundwater, only : groundwater
    use mod_groundwater_reservoir
    use mod_parameter, only : parameter
    use mod_storage

    implicit none
  
    public

contains

    subroutine groundwater_get_reservoirs(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out), target :: ptr1(d)

        integer :: i
        type(groundwater), pointer :: var
        type(groundwater_reservoir), pointer :: var1(:)

        call c_f_pointer(ptr, var)
        if (allocated(var%res)) then
            var1(1:d) => var%res(:)
            do i = 1, d
                ptr1(i) = c_loc(var1(i))
            enddo
        endif
    end subroutine

    subroutine groundwater_set_reservoirs(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(d)

        integer :: i
        type(groundwater), pointer :: var
        type(groundwater_reservoir), pointer :: tmp1

        call c_f_pointer(ptr, var)
        if (allocated(var%res)) deallocate(var%res)
        allocate(var%res(d))
        do i = 1, d
            call c_f_pointer(ptr1(i), tmp1)
            var%res(i) = tmp1
        enddo
    end subroutine
end module