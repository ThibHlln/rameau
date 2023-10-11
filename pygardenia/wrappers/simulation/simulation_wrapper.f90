module wrapper_simulation
    use iso_c_binding
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation
    use mod_utils_strings
    use mod_output_control
    use mod_forecast_output_control
    use mod_tree
    use mod_forecast_options
    use mod_optimization

    implicit none
  
    public

    type :: ptr_sim
        class(simulation), allocatable :: ptr
    end type

contains
  
    subroutine simulation_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(ptr_sim), pointer :: var
        allocate(var)
        allocate(simulation::var%ptr)
        ptr = c_loc(var)
    end subroutine

    subroutine forecast_simulation_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(ptr_sim), pointer :: var
        allocate(var)
        allocate(forecast_simulation::var%ptr)
        ptr = c_loc(var)
    end subroutine

    subroutine opti_simulation_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(ptr_sim), pointer :: var
        allocate(var)
        allocate(opti_simulation::var%ptr)
        ptr = c_loc(var)
    end subroutine
  
    subroutine simulation_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(ptr_sim), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine simulation_set_name(ptr, name) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(c_char), intent(in) :: name(1000+1)

        type(ptr_sim), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ctof(name, var%ptr%name)
    end subroutine

    subroutine simulation_get_name(ptr, name) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(c_char), intent(out) :: name(1000+1)

        type(ptr_sim), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%ptr%name, name)
    end subroutine

    subroutine simulation_set_basin_tree(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(ptr_sim), pointer :: var
        type(tree), pointer ::var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%ptr%basin_tree = var1
    end subroutine

    subroutine simulation_get_basin_tree(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(ptr_sim), pointer :: var
        type(tree), pointer ::var1

        call c_f_pointer(ptr, var)
        var1 => var%ptr%basin_tree
        ptr1 = c_loc(var1)
    end subroutine

    subroutine simulation_get_output_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(ptr_sim), pointer :: var
        type(output_control), pointer ::var1

        call c_f_pointer(ptr, var)
        var1 => var%ptr%outputc
        ptr1 = c_loc(var1)
    end subroutine

    subroutine forecast_simulation_get_forecast_output_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(ptr_sim), pointer :: var
        type(forecast_output_control), pointer :: var1

        call c_f_pointer(ptr, var)
        select type(p => var%ptr)
        type is (forecast_simulation)
            var1 => p%fcast_outputc
            ptr1 = c_loc(var1)
        end select
    end subroutine

    subroutine forecast_simulation_get_forecast_options(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(ptr_sim), pointer :: var
        type(forecast_options), pointer :: var1

        call c_f_pointer(ptr, var)
        select type(p => var%ptr)
        type is (forecast_simulation)
            var1 => p%fcast
            ptr1 = c_loc(var1)
        end select
    end subroutine

    subroutine opti_simulation_get_optimization(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(ptr_sim), pointer :: var
        type(optimization), pointer :: var1

        call c_f_pointer(ptr, var)
        select type(p => var%ptr)
        class is (opti_simulation)
            var1 => p%opt
            ptr1 = c_loc(var1)
        end select
    end subroutine

end module