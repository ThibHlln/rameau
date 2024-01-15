module wrapper_watershed
    use iso_c_binding
    use mod_watershed, only : watershed
    use mod_parameter, only : parameter
    use mod_river
    use mod_correction
    use mod_thornthwaite_reservoir
    use mod_edijatno_reservoir
    use mod_transfer_reservoir
    use mod_snow_reservoir
    use mod_pumping
    use mod_groundwater
    use mod_meteo
    use mod_halflife_correction
    use mod_utils_strings

    implicit none
  
    public

contains
  
    subroutine watershed_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(watershed), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine watershed_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine watershed_get_iwatershed(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%iwatershed
    end subroutine
    
    subroutine watershed_set_iwatershed(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        var%iwatershed = val
    end subroutine

    subroutine watershed_get_id_watershed(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%id_watershed
    end subroutine
    
    subroutine watershed_set_id_watershed(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        var%id_watershed = val
    end subroutine


    subroutine watershed_get_id_downstream(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%id_downstream
    end subroutine
    
    subroutine watershed_set_id_downstream(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        var%id_downstream = val
    end subroutine

    subroutine watershed_get_iupstream_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        integer :: ds(1)
        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%iupstream)) then
            ds = size(var%iupstream)
            d = ds(1)
        else
            d = 0
        endif
    end subroutine

    subroutine watershed_get_iupstream(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%iupstream)) then
            val = var%iupstream
        endif
    end subroutine
  
    subroutine watershed_set_iupstream(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%iupstream)) deallocate(var%iupstream)
        allocate(var%iupstream(d))
        var%iupstream = val
    end subroutine

    subroutine watershed_get_strahler_order(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%strahler_order
    end subroutine
    
    subroutine watershed_set_strahler_order(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        var%strahler_order = val
    end subroutine

    subroutine watershed_get_is_source(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%is_source
    end subroutine
    
    subroutine watershed_set_is_source(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        var%is_source= val
    end subroutine

    subroutine watershed_get_is_confluence(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(out) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%is_confluence
    end subroutine
    
    subroutine watershed_set_is_confluence(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        logical(c_bool), intent(in) :: val

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        var%is_confluence = val
    end subroutine

    subroutine watershed_get_name_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(watershed), pointer :: var

        call c_f_pointer(ptr, var)
        d = len(var%name)
    end subroutine

    subroutine watershed_get_name(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)
        type(watershed), pointer :: var

        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%name, val)
    end subroutine
    
    subroutine watershed_set_name(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(in) :: val(d + 1)
        type(watershed), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%name)) deallocate(var%name)
        allocate(character(d)::var%name)
        call copy_string_ctof(val, var%name)
    end subroutine

    subroutine watershed_set_river(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(river), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%river = var2
    end subroutine

    subroutine watershed_get_river(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%river)
    end subroutine

    subroutine watershed_set_halflife_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(halflife_correction), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%forecast = var2
    end subroutine

    subroutine watershed_get_halflife_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%forecast)
    end subroutine
  
    subroutine watershed_set_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(correction), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%correction = var2
    end subroutine

    subroutine watershed_get_correction(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%correction)
    end subroutine

    subroutine watershed_set_thornthwaite_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(thornthwaite_reservoir), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%thornthwaite = var2
    end subroutine

    subroutine watershed_get_thornthwaite_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%thornthwaite)
    end subroutine

    subroutine watershed_set_progressive_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(edijatno_reservoir), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%edijatno = var2
    end subroutine

    subroutine watershed_get_progressive_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%edijatno)
    end subroutine

    subroutine watershed_set_transfer_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(transfer_reservoir), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%transfer = var2
    end subroutine

    subroutine watershed_get_transfer_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%transfer)
    end subroutine

    subroutine watershed_set_snow_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(snow_reservoir), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%snow = var2
    end subroutine

    subroutine watershed_get_snow_reservoir(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%snow)
    end subroutine
    
    subroutine watershed_set_pumping(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(pumping), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%pumping = var2
    end subroutine

    subroutine watershed_get_pumping(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%pumping)
    end subroutine

    subroutine watershed_set_groundwater(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(groundwater), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%gw = var2
    end subroutine

    subroutine watershed_get_groundwater(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%gw)
    end subroutine

    subroutine watershed_set_meteo(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr2

        type(watershed), pointer :: var
        type(meteo), pointer :: var2
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr2, var2)
        var%meteo = var2
    end subroutine

    subroutine watershed_get_meteo(ptr, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr2

        type(watershed), pointer :: var
        call c_f_pointer(ptr, var)
        ptr2 = c_loc(var%meteo)
    end subroutine
end module