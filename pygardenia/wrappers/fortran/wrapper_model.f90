module wrapper_model
    use iso_c_binding
    use mod_model, only : model
    use mod_input_control, only : input_control
    use mod_output_control, only : output_control
    use mod_tree, only: tree
    use mod_opti_simulation
    use mod_main, only: error
    use mod_utils_strings
    use mod_optimization
    use mod_forecast

    implicit none
  
    public

contains
  
    subroutine model_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(model), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine model_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(model), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine model_set_input_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(input_control), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%inputc = var1
    end subroutine

    subroutine model_get_input_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(input_control), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%inputc
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_tree(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(tree), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%basin_tree = var1
    end subroutine

    subroutine model_get_tree(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(tree), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%basin_tree
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_opt(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(optimization), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%optic%opt = var1
    end subroutine

    subroutine model_get_opt(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(optimization), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%optic%opt
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_forecast(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(forecast), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%forecastc%fcast = var1
    end subroutine

    subroutine model_get_forecast(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(forecast), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%forecastc%fcast
        ptr1 = c_loc(var1)
    end subroutine


    subroutine model_run_simulation(ptr, name, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: name(1001)
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(opti_simulation), pointer :: sim
        character(len=1000) :: name1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call copy_string_ctof(name, name1)
        call var%run_simulation(name1, sim)
    end subroutine

    subroutine model_run_optimization(ptr, name, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: name(1001)
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(opti_simulation), pointer :: sim
        character(len=1000) :: name1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call copy_string_ctof(name, name1)
        call var%run_optimization(name1, sim, error)
    end subroutine

    subroutine model_run_forecast(ptr, name, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: name(1001)
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(opti_simulation), pointer :: sim
        character(len=1000) :: name1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call copy_string_ctof(name, name1)
        call var%run_forecast(name1, sim, error)
    end subroutine

    subroutine model_dump_to_toml(ptr, file_toml, name, ptr1, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: file_toml(len1 + 1)
        character(kind=c_char), intent(in) :: name(1001)
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(tree), pointer :: basin_tree
        character(len=len1) :: file_toml1
        character(len=1000) :: name1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, basin_tree)
        call copy_string_ctof(name, name1)
        call copy_string_ctof(file_toml, file_toml1)
        call var%dump_to_toml(file_toml1, name1, basin_tree)
    end subroutine
end module