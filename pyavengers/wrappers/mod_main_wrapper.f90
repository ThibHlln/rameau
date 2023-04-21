module wrapper_mod_main
    use iso_c_binding
    use mod_utils_strings
    use mod_main
    use mod_opti_control
    use serde_error

contains

    subroutine mod_main_get_error(ptr) bind(c)
        type(c_ptr), intent(out), target :: ptr
        type(error_type) :: default
        if (allocated(error)) then
            ptr = c_loc(error)
        else
            ptr = c_loc(default)
        endif
    end subroutine

    subroutine mod_main_set_error(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(error_type), pointer :: t
        call c_f_pointer(ptr, t)
        error = t
    end subroutine

    subroutine mod_main_get_optic(ptr) bind(c)
        type(c_ptr), intent(out), target :: ptr
        ptr = c_loc(optic)
    end subroutine

    subroutine mod_main_set_optic(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(opti_control), pointer :: t
        call c_f_pointer(ptr, t)
        optic = t
    end subroutine

    subroutine mod_main_init_model(c_file) bind(c)
        character(len=c_char), intent(in) :: c_file(1024 + 1)
        character(len=1024) :: f_file

        call copy_string_ctof(c_file, f_file)
        call init_model(f_file)
    end subroutine mod_main_init_model

    subroutine mod_main_optimize_model() bind(c)
        call optimize_model()
    end subroutine mod_main_optimize_model

    subroutine mod_main_run_model() bind(c)
        call run_model()
    end subroutine mod_main_run_model

    subroutine mod_main_flush_model() bind(c)
        call flush_model()
    end subroutine mod_main_flush_model

end module wrapper_mod_main