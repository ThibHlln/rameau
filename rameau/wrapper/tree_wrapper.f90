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
    use mod_watershed, only: watershed
    use mod_tree
    use mod_main, only: error
    use mod_utils_strings

    implicit none
  
    public

contains
  
    subroutine tree_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(tree), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine tree_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine tree_set_watersheds(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(1:d)

        integer :: i
        type(tree), pointer :: var
        type(watershed), pointer :: var2

        call c_f_pointer(ptr, var)
        if (allocated(var%watersheds)) deallocate(var%watersheds)
        allocate(var%watersheds(d))
        do i=1, d
            call c_f_pointer(ptr1(i), var2)
            var%watersheds(i) = var2
            var%watersheds(i)%iwatershed = i ! Default value
            var%watersheds(i)%id_watershed = i ! Default value
            var%watersheds(i)%id_downstream = 0 ! Default value
        enddo
        var%nwatershed = d

        call var%init_river_delay_time() ! Needed by set_max_array_sizes
        call var%set_max_array_sizes() ! Initialize constants nmax_conc/nmax_prop
    end subroutine

    subroutine tree_get_watersheds_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        integer :: ds(1)
        type(tree), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%watersheds)) then
            ds = size(var%watersheds)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine tree_get_watersheds(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), target, intent(out) :: ptr1(d)

        integer :: i
        type(tree), pointer :: var
        type(watershed), pointer :: var1(:)

        call c_f_pointer(ptr, var)
        if (allocated(var%watersheds)) then
            var1(1:d) => var%watersheds(:)
            do i=1, d
                ptr1(i) = c_loc(var1(i))
            enddo
        endif
    end subroutine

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

    subroutine tree_read_tree_from_file(ptr, file, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: file(len1 + 1)

        type(tree), pointer :: var
        character(len=len1) :: var1
        call c_f_pointer(ptr, var)
        call copy_string_ctof(file, var1)
        call var%read_tree_from_file(var1, error)
        if (allocated(error)) return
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

    subroutine tree_get_int(ptr, val, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val
        integer(c_int), intent(in) :: id

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        if (id == 0) then
            val = var%nmax_conc
        endif
    end subroutine
end module