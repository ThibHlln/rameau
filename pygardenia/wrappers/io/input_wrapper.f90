module wrapper_input
    use iso_c_binding
    use datetime_module
    use mod_input
    use mod_my_date

contains
    subroutine input_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(input), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine input_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(input), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine input_get_nodata(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(input), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%nodata
    end subroutine

    subroutine input_set_nodata(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(input), pointer :: var
        call c_f_pointer(ptr, var)
        var%nodata = val
    end subroutine

    subroutine input_get_nbasin(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(input), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%nbasin
    end subroutine

    subroutine input_set_nbasin(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(input), pointer :: var
        call c_f_pointer(ptr, var)
        var%nbasin = val
    end subroutine

    subroutine input_get_ntimestep(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: val

        type(input), pointer :: var
        call c_f_pointer(ptr, var)
        val = var%ntimestep
    end subroutine

    subroutine input_set_ntimestep(ptr, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: val

        type(input), pointer :: var
        call c_f_pointer(ptr, var)
        var%ntimestep = val
    end subroutine

    subroutine input_get_data_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d(2)
        integer(c_int), intent(out) :: alloc
        type(input), pointer :: t

        call c_f_pointer(ptr, t)
        if (allocated(t%data)) then
            d(:) = shape(t%data)
            alloc = 1
        else
            d(:) = 0
            alloc = 0
        endif
    end subroutine

    subroutine input_get_data(ptr, d, var) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        real(c_float), intent(out) :: var(d(1), d(2))

        type(input), pointer :: t

        call c_f_pointer(ptr, t)
        if (allocated(t%data)) then
            var(:, :) = t%data(:, :)
        endif
    end subroutine

    subroutine input_set_data(ptr, d, var) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        real(c_float), intent(in) :: var(d(1), d(2))

        type(input), pointer :: t

        call c_f_pointer(ptr, t)

        if (allocated(t%data)) deallocate(t%data)
        allocate(t%data(d(1), d(2)))
        t%data(:, :) = var(:, :)
    end subroutine
    
    subroutine input_get_dates_size(ptr, d, alloc) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d
        integer(c_int), intent(out) :: alloc
        type(input), pointer :: t
        integer :: ds(1)
        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) then
            ds = shape(t%dates)
            d = ds(1)
            alloc = 1
        else
            d = 0
            alloc = 0
        endif
    end subroutine

    subroutine input_get_dates(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(out) :: ptr1(d)

        integer :: i
        type(input), pointer :: t
        type(datetime), pointer :: t1(:)

        call c_f_pointer(ptr, t)
        t1(1:d) => t%dates(:)%date
        do i = 1, d
            ptr1(i) = c_loc(t1(i))
        enddo
    end subroutine

    subroutine input_set_dates(ptr, ptr1, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d
        type(c_ptr), intent(in) :: ptr1(d)

        integer :: i
        type(input), pointer :: t
        type(datetime), pointer :: tmp1
        type(my_date), pointer :: tmp2(:)

        call c_f_pointer(ptr, t)
        if (allocated(t%dates)) deallocate(t%dates)
        allocate(t%dates(d))
        tmp2(1:d) => t%dates(:)
        do i = 1, d
            call c_f_pointer(ptr1(i), tmp1)
            call tmp2(i)%init(tmp1)
        enddo
    end subroutine
end module wrapper_input