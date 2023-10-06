module wrapper_output
    use iso_c_binding
    use mod_output

contains
    subroutine output_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(output), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine output_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(output), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine output_get_data_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d(2)
        integer(c_int), intent(out) :: alloc
        type(output), pointer :: t

        call c_f_pointer(ptr, t)
        if (allocated(t%data)) then
            d(:) = shape(t%data)
            alloc = 1
        else
            d(:) = 0
            alloc = 0
        endif
    end subroutine

    subroutine output_get_data(ptr, d, var) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        real(c_float), intent(out) :: var(d(1), d(2))

        type(output), pointer :: t
        call c_f_pointer(ptr, t)

        if (allocated(t%data)) then
            var(:, :) = t%data(:, :)
        endif
    end subroutine

    subroutine output_set_data(ptr, d, var) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        real(c_float), intent(in) :: var(d(1), d(2))

        type(output), pointer :: t

        call c_f_pointer(ptr, t)

        if (allocated(t%data)) deallocate(t%data)
        allocate(t%data(d(1), d(2)))
        t%data(:, :) = var(:, :)
    end subroutine

end module wrapper_output