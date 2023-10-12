module groundwater_wrapper
    use iso_c_binding
    use mod_groundwater, only : groundwater
    use mod_groundwater_reservoir
    use mod_parameter, only : parameter
    use mod_storage

    implicit none
  
    public

contains
  
    subroutine gw_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(groundwater), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine gw_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine
  
    subroutine gw_set_weight(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        var%weight = val
    end subroutine

    subroutine gw_get_weight(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%weight
    end subroutine

    subroutine gw_set_baselevel(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater), pointer :: var
        type(parameter), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%base_level = var2
    end subroutine

    subroutine gw_get_baselevel(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%base_level)
    end subroutine

    subroutine gw_set_storage(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(groundwater), pointer :: var
        type(storage), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%storage = var2
    end subroutine

    subroutine gw_get_storage(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%storage)
    end subroutine

    subroutine gw_set_watertable(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        var%watertable_reservoir = val
    end subroutine

    subroutine gw_get_watertable(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%watertable_reservoir
    end subroutine

    subroutine gw_get_reservoir_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        type(groundwater), pointer :: var
        integer :: ds(1)
        call c_f_pointer(ptr, var)
        if (allocated(var%res)) then
            ds = shape(var%res)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine gw_get_reservoir(ptr, ptr1, d) bind(c)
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

    subroutine gw_set_reservoir(ptr, ptr1, d) bind(c)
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

    subroutine gw_set_obslim(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: val(2)

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)

        if (allocated(var%obslim)) deallocate(var%obslim)
        allocate(var%obslim(2))
        var%obslim = val
    end subroutine

    subroutine gw_get_obslim(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(out) :: val(2)

        type(groundwater), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%obslim)) then
            val = var%obslim
        endif
    end subroutine
end module