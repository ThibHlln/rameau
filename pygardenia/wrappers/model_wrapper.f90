module wrapper_model
    use iso_c_binding
    use datetime_module
    use mod_model, only : model
    use mod_input_control, only : input_control
    use mod_output_control, only : output_control
    use mod_tree, only: tree
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation
    use mod_main, only: error
    use mod_utils_strings
    use mod_optimization
    use mod_forecast_options
    use mod_files
    use mod_keywords
    use mod_states_control

    use wrapper_simulation, only: ptr_sim

    implicit none
  
    public

contains
  
    subroutine model_alloc(ptr) bind(c)
        type(c_ptr), intent(out) :: ptr

        type(model), pointer :: var
        allocate(var)

        call init_keywords()

        ptr = c_loc(var)
    end subroutine
  
    subroutine model_dealloc(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(model), pointer :: var
        call c_f_pointer(ptr, var)
        deallocate(var)
    end subroutine

    subroutine model_set_default_starting_date(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(model), pointer :: var
        call c_f_pointer(ptr, var)
        var%starting_date = datetime(1900, 1, 1, 0, 0, 0)
        var%istarting_date = 1
    end subroutine

    subroutine model_set_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(datetime), pointer :: var1
        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%starting_date = var1
        call var%set_istarting_date(error)
    end subroutine

    subroutine model_get_starting_date(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        call c_f_pointer(ptr, var)
        ptr1 = c_loc(var%starting_date)
    end subroutine

    subroutine model_set_init_states(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(states_control), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%init_statesc = var1
        call var%check_statesc_nbasin(error)
        if (allocated(error)) return
    end subroutine

    subroutine model_get_init_states(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(states_control), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%init_statesc
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_input_control(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(input_control), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%inputc = var1
        call var%check_inputc_nbasin(error)
        if (allocated(error)) return
        call var%inputc%apply_meteo_weights(var%basin_tree, error)
        if (allocated(error)) return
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

    subroutine model_set_forecast_options(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(forecast_options), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%forecastc%fcast = var1
    end subroutine

    subroutine model_get_forecast_options(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(forecast_options), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%forecastc%fcast
        ptr1 = c_loc(var1)
    end subroutine


    subroutine model_run_simulation(ptr, name, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: name(1001)
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim
        character(len=1000) :: name1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call copy_string_ctof(name, name1)
        select type(p => sim%ptr)
        class is (simulation)
            call var%run_simulation(name1, sim%ptr)
        end select
    end subroutine

    subroutine model_run_optimization(ptr, name, ptr1, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: name(1001)
        type(c_ptr), intent(in) :: ptr1
        type(c_ptr), intent(in) :: ptr2

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim
        type(optimization), pointer :: opt
        character(len=1000) :: name1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call c_f_pointer(ptr2, opt)
        call copy_string_ctof(name, name1)
        select type(p => sim%ptr)
        class is (opti_simulation)
            call var%run_optimization(name1, sim%ptr, error, opt)
        end select
    end subroutine

    subroutine model_run_forecast(ptr, name, ptr1, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        character(kind=c_char), intent(in) :: name(1001)
        type(c_ptr), intent(in) :: ptr1
        type(c_ptr), intent(in) :: ptr2

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim
        type(forecast_options), pointer :: fcast
        character(len=1000) :: name1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call c_f_pointer(ptr2, fcast)
        call copy_string_ctof(name, name1)
        select type(p => sim%ptr)
        class is (forecast_simulation)
            call var%run_forecast(name1, sim%ptr, error, fcast)
        end select
    end subroutine

    subroutine model_set_inputc_forecast(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(input_control), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)

        call var%forecastc%fcast_inputc%allocate_all_meteo_inputs()
        if (allocated(var1%rainfall%data)) then
            var%forecastc%fcast_inputc%rainfall = var1%rainfall
        endif
        if (allocated(var1%pet%data)) then
            var%forecastc%fcast_inputc%pet = var1%pet
        endif
        if (allocated(var1%snow%data)) then
            var%forecastc%fcast_inputc%snow = var1%snow
        endif
        if (allocated(var1%temperature%data)) then
            var%forecastc%fcast_inputc%temperature = var1%temperature
        endif
        call var%forecastc%fcast_inputc%set_deltat()
    end subroutine

    subroutine model_set_default_init_states(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(model), pointer :: var

        call c_f_pointer(ptr, var)
        call var%init_statesc%set_default_states( &
            var%basin_tree%nbasin, &
            var%basin_tree%ngw_reservoir &
        )
    end subroutine

    subroutine model_set_default_inputc_forecast(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(model), pointer :: var

        call c_f_pointer(ptr, var)

        call var%forecastc%fcast_inputc%allocate_all_meteo_inputs()
        if (allocated(var%inputc%rainfall%data)) then
            var%forecastc%fcast_inputc%rainfall = var%inputc%rainfall
        endif
        if (allocated(var%inputc%pet%data)) then
            var%forecastc%fcast_inputc%pet = var%inputc%pet
        endif
        if (allocated(var%inputc%snow%data)) then
            var%forecastc%fcast_inputc%snow = var%inputc%snow
        endif
        if (allocated(var%inputc%temperature%data)) then
            var%forecastc%fcast_inputc%temperature = var%inputc%temperature
        endif
        call var%forecastc%fcast_inputc%set_deltat()
    end subroutine

    subroutine model_dump_to_toml(ptr, file_toml, name, ptr1, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: file_toml(len1 + 1)
        character(kind=c_char), intent(in) :: name(1000 + 1)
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

    subroutine model_load_from_toml(ptr, file_toml, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: file_toml(len1 + 1)

        type(model), pointer :: var
        character(len=len1) :: file_toml1

        call c_f_pointer(ptr, var)
        call copy_string_ctof(file_toml, file_toml1)
        call var%load_from_toml(file_toml1, error)
        if (allocated(error)) return
    end subroutine
end module