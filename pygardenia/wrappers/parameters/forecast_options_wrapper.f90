module wrapper_forecast
    use iso_c_binding
    use datetime_module
    use mod_forecast_options, only : forecast_options
    use mod_utils_strings
    use mod_input_control

    implicit none
  
    public

contains
  
    subroutine forecast_options_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(forecast_options), pointer :: var
        allocate(var)
        var%forecast = .false.
        ptr = c_loc(var)
    end subroutine
  
    subroutine forecast_options_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine forecast_options_set_default_emission_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        var%emission_date = datetime(1900, 1, 1, 0, 0, 0)
    end subroutine

  
    subroutine forecast_options_set_emission_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_options), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%emission_date = var1
    end subroutine

    subroutine forecast_options_get_emission_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%emission_date)
    end subroutine

    subroutine forecast_options_set_default_pumping_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        var%pumping_date = datetime(1900, 1, 1, 0, 0, 0)
    end subroutine

  
    subroutine forecast_options_set_pumping_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_options), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%pumping_date = var1
    end subroutine

    subroutine forecast_options_get_pumping_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%pumping_date)
    end subroutine

    subroutine forecast_options_set_scope(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)

        var%scope = timedelta(seconds=val)
    end subroutine
    
    subroutine forecast_options_get_scope(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        val = int(var%scope%total_seconds())
    end subroutine

    subroutine forecast_options_get_input_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(forecast_options), pointer :: val

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%inputc)
    end subroutine

    subroutine forecast_options_set_input_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(forecast_options), pointer :: val
        type(input_control), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        val%inputc = val1
    end subroutine

    subroutine forecast_options_get_year_members_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) then
            d = size(var%year_members)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine forecast_options_get_year_members(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) then
            val(:) = var%year_members
        endif
    end subroutine

    subroutine forecast_options_set_year_members(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%year_members)) deallocate(var%year_members)
        allocate(var%year_members(d))
        var%year_members(:) = val(:)
    end subroutine

    subroutine forecast_options_get_quantiles_output(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (var%quantiles_output) then
            val = 1
        else
            val = 0
        endif
    end subroutine

    subroutine forecast_options_set_quantiles_output(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (val /= 0) then
            var%quantiles_output = .true.
        else
            var%quantiles_output = .false.
        endif
    end subroutine

    subroutine forecast_options_get_norain(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (var%norain) then
            val = 1
        else
            val = 0
        endif
    end subroutine

    subroutine forecast_options_set_norain(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (val /= 0) then
            var%norain = .true.
        else
            var%norain = .false.
        endif
    end subroutine

    subroutine forecast_options_get_quantiles_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%quantiles)) then
            d = size(var%quantiles)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine forecast_options_get_quantiles(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%quantiles)) then
            val(:) = var%quantiles
        endif
    end subroutine

    subroutine forecast_options_set_quantiles(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%quantiles)) deallocate(var%quantiles)
        allocate(var%quantiles(d))
        var%quantiles(:) = val(:)
    end subroutine

    subroutine forecast_options_set_correction(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(c_char), intent(in) :: val(d + 1)

        type(forecast_options), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%correction)) deallocate(var%correction)
        allocate(character(d)::var%correction)
        call copy_string_ctof(val, var%correction)
    end subroutine

    subroutine forecast_options_get_correction_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        d = len(var%correction)
    end subroutine

    subroutine forecast_options_get_correction(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        character(len=c_char), intent(out) :: val(d + 1)

        type(forecast_options), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%correction, val)
    end subroutine

end module