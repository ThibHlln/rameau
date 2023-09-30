module wrapper_mod_main
    use iso_c_binding

    use mod_utils_strings
    use mod_main, only: error
    use serde_error

contains

    subroutine mod_main_get_error(ptr) bind(c)
        type(c_ptr), intent(out), target :: ptr

        if (.not. allocated(error)) then
            allocate(error)
            error%stat = 0
            error%message = ''
        endif
        ptr = c_loc(error)
    end subroutine

    subroutine mod_main_set_error(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(error_type), pointer :: t
        call c_f_pointer(ptr, t)
        error = t
    end subroutine

    !subroutine mod_main_get_outputc(ptr) bind(c)
    !    type(c_ptr), intent(out), target :: ptr
    !    ptr = c_loc(outputc)
    !end subroutine

    !subroutine mod_main_load_model_from_toml(c_file) bind(c)
    !    character(len=c_char), intent(in) :: c_file(1024 + 1)
    !    character(len=1024) :: f_file

    !    call copy_string_ctof(c_file, f_file)
    !    call load_model_from_toml(f_file)
    !end subroutine mod_main_load_model_from_toml

    !subroutine mod_main_update_toml(old_file, new_file) bind(c)
    !    character(len=c_char), intent(in) :: old_file(1024 + 1)
    !    character(len=c_char), intent(in) :: new_file(1024 + 1)
    !    character(len=1024) :: f_file
    !    character(len=1024) :: f_file2

    !    call copy_string_ctof(old_file, f_file)
    !    call copy_string_ctof(new_file, f_file2)
    !    call update_toml(f_file, f_file2)
    !end subroutine mod_main_update_toml

    !subroutine mod_main_init_model() bind(c)
    !    call init_model()
    !end subroutine mod_main_init_model

    !subroutine mod_main_reset_model() bind(c)
    !    call reset_model()
    !end subroutine mod_main_reset_model

    !subroutine mod_main_run_model() bind(c)
    !    call run_model()
    !end subroutine mod_main_run_model

    !subroutine mod_main_optimize_model() bind(c)
    !    call optimize_model()
    !end subroutine mod_main_optimize_model

    !subroutine mod_main_forecast_model() bind(c)
    !    call forecast_model()
    !end subroutine mod_main_forecast_model

    !subroutine mod_main_write_model_outputs() bind(c)
    !    call write_model_outputs()
    !end subroutine mod_main_write_model_outputs

    !subroutine mod_main_write_forecast_outputs() bind(c)
    !    call write_forecast_outputs()
    !end subroutine mod_main_write_forecast_outputs

end module wrapper_mod_main