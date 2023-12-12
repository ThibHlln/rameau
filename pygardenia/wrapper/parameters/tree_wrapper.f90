module wrapper_tree
    use iso_c_binding
    use mod_basin, only: basin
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

    subroutine tree_set_basins(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(1:d)

        integer :: i
        type(tree), pointer :: var
        type(basin), pointer :: var2

        call c_f_pointer(ptr, var)
        if (allocated(var%basins)) deallocate(var%basins)
        allocate(var%basins(d))
        do i=1, d
            call c_f_pointer(ptr1(i), var2)
            var%basins(i) = var2
        enddo
    end subroutine

    subroutine tree_get_basins_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        integer :: ds(1)
        type(tree), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%basins)) then
            ds = size(var%basins)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
            
    end subroutine

    subroutine tree_get_basins(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), target, intent(out) :: ptr1(d)

        integer :: i
        type(tree), pointer :: var
        type(basin), pointer :: var1(:)

        call c_f_pointer(ptr, var)
        if (allocated(var%basins)) then
            var1(1:d) => var%basins(:)
            do i=1, d
                ptr1(i) = c_loc(var1(i))
            enddo
        endif
    end subroutine

    subroutine tree_set_nbasin(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        var%nbasin = val
    end subroutine

    subroutine tree_get_nbasin(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%nbasin
    end subroutine

    subroutine tree_set_nconfl(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        var%nconfl = val
    end subroutine

    subroutine tree_get_nconfl(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%nconfl
    end subroutine

    subroutine tree_set_ngw_reservoir(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        var%ngw_reservoir = val
    end subroutine

    subroutine tree_get_ngw_reservoir(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%ngw_reservoir
    end subroutine

    subroutine tree_sub_set_nconfl(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        call var%set_nconfl()
    end subroutine

    subroutine tree_sub_set_ngw_reservoir(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        call var%set_ngw_reservoir()
    end subroutine

    subroutine tree_sub_set_strahler_order(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        call var%set_strahler_order()
    end subroutine

    subroutine tree_sub_set_meteo(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        call var%set_meteo()
    end subroutine

    subroutine tree_sub_set_obslim(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(tree), pointer :: var
        call c_f_pointer(ptr, var)
        call var%set_obslim()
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
end module