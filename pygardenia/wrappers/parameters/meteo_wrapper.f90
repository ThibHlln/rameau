module wrapper_meteo
    use iso_c_binding
    use mod_meteo

    implicit none
  
    public

contains
  
    subroutine meteo_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(meteo), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine meteo_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(meteo), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine meteo_get_zones_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        integer :: ds(1)
        type(meteo), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%zones)) then
            ds = size(var%zones)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine meteo_get_zones(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(meteo), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%zones)) then
            val = var%zones
        endif
    end subroutine
  
    subroutine meteo_set_zones(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(meteo), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%zones)) deallocate(var%zones)
        allocate(var%zones(d))
        var%zones = val
    end subroutine

    subroutine meteo_get_weights_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        integer :: ds(1)
        type(meteo), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%weights)) then
            ds = size(var%weights)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine meteo_get_weights(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        real(c_float), intent(out) :: val(d)

        type(meteo), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%weights)) then
            val = var%weights
        endif
    end subroutine
  
    subroutine meteo_set_weights(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        real(c_float), intent(in) :: val(d)

        type(meteo), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%weights)) deallocate(var%weights)
        allocate(var%weights(d))
        var%weights = val
    end subroutine
end module