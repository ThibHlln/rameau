module wrapper_serde_error
    use iso_c_binding
    use serde_error
    use mod_utils_strings

contains

    subroutine error_type_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr
        type(error_type), pointer :: t
        allocate(t)
        ptr = c_loc(t)
    end subroutine
  
    subroutine error_type_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(error_type), pointer :: t
        call c_f_pointer(ptr, t)
        deallocate(t)
    end subroutine

    subroutine error_type_set_stat(ptr, val) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(error_type), pointer :: my
        integer(c_int), intent(in) :: val
        call c_f_pointer(ptr, my)
        my%stat = val
    end subroutine

    subroutine error_type_get_stat(ptr, val) bind(C)
        type(c_ptr), intent(in) :: ptr
        type(error_type), pointer :: my
        integer(c_int), intent(out) :: val
        call c_f_pointer(ptr, my)
        val = my%stat
    end subroutine

    subroutine error_type_get_message(ptr, str2_copy, str2_len) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: str2_len
        character(kind=c_char), intent(out) :: str2_copy(str2_len + 1)
        type(error_type), pointer :: my
        call c_f_pointer(ptr, my)
        if (allocated(my%message)) then
            call copy_string_ftoc(my%message, str2_copy)
        endif
    end subroutine
  
    subroutine error_type_get_message_size(ptr, str2_len) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: str2_len
        type(error_type), pointer :: my
        call c_f_pointer(ptr, my)
        str2_len = len(my%message)
    end subroutine
  
    subroutine error_type_set_message(ptr, new_str2, str2_len) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: str2_len
        character(kind=c_char), intent(in) :: new_str2(str2_len+1)
        type(error_type), pointer :: my
        call c_f_pointer(ptr, my)
        if (allocated(my%message)) deallocate(my%message)
        allocate(character(str2_len) :: my%message)
        call copy_string_ctof(new_str2, my%message)
    end subroutine

end module