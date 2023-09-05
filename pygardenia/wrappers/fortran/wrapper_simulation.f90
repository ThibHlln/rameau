module wrapper_simulation
    use iso_c_binding
    use mod_opti_simulation
    use mod_utils_strings
    use mod_output_control
    use mod_tree

    implicit none
  
    public

contains
  
    subroutine simulation_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(opti_simulation), pointer :: var
        allocate(var)
        ptr = c_loc(var)
    end subroutine
  
    subroutine simulation_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(opti_simulation), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine simulation_set_name(ptr, name) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(c_char), intent(in) :: name(1000+1)

        type(opti_simulation), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ctof(name, var%name)
    end subroutine

    subroutine simulation_get_name(ptr, name) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(c_char), intent(out) :: name(1000+1)

        type(opti_simulation), pointer :: var
        call c_f_pointer(ptr, var)
        call copy_string_ftoc(var%name, name)
    end subroutine

    subroutine simulation_set_basin_tree(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(opti_simulation), pointer :: var
        type(tree), pointer ::var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%basin_tree = var1
    end subroutine

    subroutine simulation_get_basin_tree(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(opti_simulation), pointer :: var
        type(tree), pointer ::var1

        call c_f_pointer(ptr, var)
        var1 => var%basin_tree
        ptr1 = c_loc(var1)
    end subroutine

    subroutine simulation_get_output_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(opti_simulation), pointer :: var
        type(output_control), pointer ::var1

        call c_f_pointer(ptr, var)
        var1 => var%outputc
        ptr1 = c_loc(var1)
    end subroutine
end module