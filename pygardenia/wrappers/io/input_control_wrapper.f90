
module wrapper_input_control
    use iso_c_binding
    use datetime_module
    use mod_input_control, only : input_control
    use mod_input, only : input
    use mod_input_format
    use mod_main, only : error
    use mod_files
    use mod_tree

    implicit none
  
    public

    private :: get_process, set_process

contains
  
    subroutine input_control_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(input_control), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine input_control_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_control), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine input_control_get_nbasin(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(input_control), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%nbasin
    end subroutine

    subroutine input_control_set_nbasin(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(input_control), pointer :: var
        call c_f_pointer(ptr, var)
        var%nbasin = val
    end subroutine

    subroutine input_control_get_rainfall(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        call get_process(val%rainfall, ptr1)
    end subroutine

    subroutine input_control_set_rainfall(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)

        call set_process(val%rainfall, val1)
    end subroutine

    subroutine input_control_get_pet(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        call get_process(val%pet, ptr1)
    end subroutine

    subroutine input_control_set_pet(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)

        call set_process(val%pet, val1)
    end subroutine

    subroutine input_control_get_temperature(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        call get_process(val%temperature, ptr1)
    end subroutine

    subroutine input_control_set_temperature(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)

        call set_process(val%temperature, val1)
    end subroutine

    subroutine input_control_get_snow(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        call get_process(val%snow, ptr1)
    end subroutine

    subroutine input_control_set_snow(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)

        call set_process(val%snow, val1)
    end subroutine

    subroutine input_control_get_riverobs(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%riverobs)
    end subroutine

    subroutine input_control_set_riverobs(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        integer :: i, j
        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        if (allocated(val1%data)) then
            do i=1, size(val1%data, dim=1)
                do j=1, size(val1%data, dim=2)
                    if (isnan(val1%data(i, j))) then
                        val1%data(i, j) = -2
                    endif
                enddo
            enddo
        endif
        val%riverobs = val1
    end subroutine

    subroutine input_control_get_riverpumping(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%riverpumping)
    end subroutine

    subroutine input_control_set_riverpumping(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        val%riverpumping = val1
    end subroutine

    subroutine input_control_get_groundwaterobs(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%groundwaterobs)
    end subroutine

    subroutine input_control_set_groundwaterobs(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        integer :: i,j
        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        if (allocated(val1%data)) then
            do i=1, size(val1%data, dim=1)
                do j=1, size(val1%data, dim=2)
                    if (isnan(val1%data(i, j))) then
                        val1%data(i, j) = 9999.
                    endif
                enddo
            enddo
        endif
        val%groundwaterobs = val1
    end subroutine

    subroutine input_control_get_groundwaterpumping(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%groundwaterpumping)
    end subroutine

    subroutine input_control_set_groundwaterpumping(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        val%groundwaterpumping = val1
    end subroutine

    subroutine input_control_get_input_format(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        ptr1 = c_loc(val%fmt)
    end subroutine

    subroutine input_control_set_input_format(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input_format), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        val%fmt = val1
    end subroutine

    subroutine input_control_check_size(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(input), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)

        call val%check_size(val1, error)
        if (allocated(error)) return
    end subroutine

    subroutine input_control_allocate_all_meteo_inputs(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_control), pointer :: val

        call c_f_pointer(ptr, val)
        call val%allocate_all_meteo_inputs()
    end subroutine

    subroutine get_process(val, ptr1)
        class(input), allocatable, target, intent(inout) :: val
        type(c_ptr), intent(out) :: ptr1

        type(input), pointer :: val1

        if (.not. allocated(val)) allocate(input::val)
        val1 => val
        ptr1 = c_loc(val1)
    end subroutine

    subroutine set_process(val, val1)
        class(input), allocatable, intent(inout) :: val
        type(input), intent(in) :: val1

        if (allocated(val)) deallocate(val)
        allocate(input::val)

        select type(q => val)
        type is (input)
            q = val1
        end select
    end subroutine

    subroutine input_control_set_filenames(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: var
        type(files), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%filenames = var1
    end subroutine

    subroutine input_control_get_filenames(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(input_control), pointer :: var
        type(files), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%filenames
        ptr1 = c_loc(var1)
    end subroutine

    subroutine input_control_read_data_from_files(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: val
        type(files), pointer :: val1

        call c_f_pointer(ptr, val)
        call c_f_pointer(ptr1, val1)
        call val%read_meteo_from_files(val1, error)
        if (allocated(error)) return
        call val%read_observation_from_files(val1, error)
        if (allocated(error)) return
    end subroutine

    subroutine input_control_apply_meteo_weights(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(input_control), pointer :: var
        type(tree), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var%apply_meteo_weights(var1, error)
    end subroutine

    subroutine input_control_sub_set_deltat(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_control), pointer :: var
        call c_f_pointer(ptr, var)
        call var%set_deltat()
    end subroutine

    subroutine input_control_get_deltat_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc

        integer :: ds(1)
        type(input_control), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%deltat)) then
            ds = size(var%deltat)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine input_control_get_deltat(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(out) :: val(d)

        type(input_control), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%deltat)) then
            val = int(var%deltat(:)%total_seconds())
        endif
    end subroutine
  
    subroutine input_control_set_deltat(ptr, val, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: val(d)

        integer :: i
        type(input_control), pointer :: var
        call c_f_pointer(ptr, var)
        if (allocated(var%deltat)) deallocate(var%deltat)
        allocate(var%deltat(d))
        do i = 1, d
            var%deltat(i) = timedelta(seconds=val(i))
        enddo
    end subroutine

end module