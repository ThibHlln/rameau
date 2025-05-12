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
module wrapper_tree
    use iso_c_binding
    use mod_tree

    implicit none
  
    public

contains

    subroutine tree_set_connection(ptr, d, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        integer(c_int), intent(in) :: val(d(1), d(2))

        type(tree), pointer :: var
        integer :: i

        call c_f_pointer(ptr, var)

        do i = 1, d(2)
            var%watersheds(i)%iwatershed = val(1, i)
            var%watersheds(i)%id_watershed = val(2, i)
            var%watersheds(i)%id_downstream = val(3, i)
        enddo

        call var%set_strahler_order()
        call var%set_default_meteo() ! Depends on iwatershed
    end subroutine

    subroutine tree_get_connection(ptr, d, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        integer(c_int), intent(out) :: val(d(1), d(2))

        type(tree), pointer :: var
        integer :: i

        call c_f_pointer(ptr, var)

        do i = 1, d(2)
            val(1, i) = var%watersheds(i)%iwatershed
            val(2, i) = var%watersheds(i)%id_watershed
            val(3, i) = var%watersheds(i)%id_downstream
        enddo
    end subroutine

    subroutine tree_get_steps_to_update_size(ptr, ibas, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ibas
        integer(c_int), intent(out) :: d(2)

        integer :: n
        type(tree), pointer :: var

        call c_f_pointer(ptr, var)

        call var%get_step_to_update_size(ibas, n)
        d(1) = n
        d(2) = 5
    end subroutine

    subroutine tree_get_steps_to_update(ptr, ibas, d, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ibas
        integer(c_int), intent(in) :: d(2)
        real(c_float), intent(out) :: val(d(1), d(2))

        type(tree), pointer :: var
        real :: val2(d(1), d(2))

        call c_f_pointer(ptr, var)

        call var%get_step_to_update(ibas, d(1), val2)
        val = val2
    end subroutine
end module