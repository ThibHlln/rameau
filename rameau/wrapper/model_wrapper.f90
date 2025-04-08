! Copyright 2025, BRGM
! 
! This file is part of Rameau.
! 
! Rameau is free software: you can redistribute it and/or modify it under the
! terms of the GNU General Public License as published by the Free Software
! Foundation, either version 3 of the License, or (at your option) any later
! version.
! 
! Rameau is distributed in the hope that it will be useful, but WITHOUT ANY
! WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A
! PARTICULAR PURPOSE. See the GNU General Public License for more details.
! 
! You should have received a copy of the GNU General Public License along with
! Rameau. If not, see <https://www.gnu.org/licenses/>.
!
module wrapper_model
    use iso_c_binding
    use serde_error

    use mod_model, only : model
    use mod_input_collection, only : input_collection
    use mod_output_collection, only : output_collection
    use mod_tree, only: tree
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation
    use mod_utils_strings
    use mod_optimization_settings
    use mod_forecast_settings
    use mod_files
    use mod_states_collection
    use mod_simulation_settings

    use mod_toml_utils

    use wrapper_simulation, only: ptr_sim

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

    subroutine model_set_init_states(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(states_collection), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)

        var%init_statesc = var1
    end subroutine

    subroutine model_get_init_states(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(states_collection), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%init_statesc
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_inputs(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(input_collection), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        
        if (.not. allocated(var1%snow)) then
            allocate(input::var1%snow)
        endif

        if (.not. allocated(var1%temperature)) then
            allocate(input::var1%temperature)
        endif

        var%inputc = var1

        call var%inputc%check_required_field(var%error)
        if (allocated(var%error)) return

        call var%inputc%check_meteo_size(var%error)
        if (allocated(var%error)) return
    end subroutine

    subroutine model_get_inputs(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(input_collection), pointer :: var1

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
        var%watershed_tree = var1
    end subroutine

    subroutine model_get_tree(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(tree), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%watershed_tree
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_optimization_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(optimization_settings), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%opti_opts = var1
    end subroutine

    subroutine model_get_optimization_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(optimization_settings), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%opti_opts
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_forecast_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(forecast_settings), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%fcast_opts= var1
    end subroutine

    subroutine model_get_forecast_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(forecast_settings), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%fcast_opts
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_set_simulation_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(simulation_settings), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        var%sim_opts = var1
    end subroutine

    subroutine model_get_simulation_settings(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(simulation_settings), pointer :: var1

        call c_f_pointer(ptr, var)
        var1 => var%sim_opts
        ptr1 = c_loc(var1)
    end subroutine

    subroutine model_create_simulation(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        select type(p => sim%ptr)
        class is (simulation)
            call var%create_simulation(p, var%error)
        end select
    end subroutine

    subroutine model_run_simulation(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        select type(p => sim%ptr)
        class is (simulation)
            call var%run_simulation(p, var%error)
        end select
    end subroutine

    subroutine model_run_optimization(ptr, ptr1, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1
        type(c_ptr), intent(in) :: ptr2

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim
        type(optimization_settings), pointer :: opt

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call c_f_pointer(ptr2, opt)
        select type(p => sim%ptr)
        class is (opti_simulation)
            call var%run_optimization(sim%ptr, var%error, opt)
        end select
    end subroutine

    subroutine model_run_forecast(ptr, ptr1, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1
        type(c_ptr), intent(in) :: ptr2

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim
        type(forecast_settings), pointer :: fcast

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call c_f_pointer(ptr2, fcast)
        select type(p => sim%ptr)
        class is (forecast_simulation)
            call var%run_forecast(sim%ptr, var%error, fcast)
        end select
    end subroutine

    subroutine model_set_default_init_states(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(model), pointer :: var

        call c_f_pointer(ptr, var)
        call var%init_statesc%allocate_states( &
            var%watershed_tree%nwatershed, var%watershed_tree%ngw_reservoir, &
            var%watershed_tree%nmax_conc, var%watershed_tree%nmax_prop &
        )
    end subroutine

    subroutine model_dump_to_toml(ptr, file_toml, ptr1, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: file_toml(len1 + 1)
        type(c_ptr), intent(in) :: ptr1

        type(model), pointer :: var
        type(tree), pointer :: watershed_tree
        character(len=len1) :: file_toml1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, watershed_tree)
        call copy_string_ctof(file_toml, file_toml1)
        call to_toml( &
            file_toml1, &
            var%inputc%filenames, &
            var%inputc%fmt, &
            var%output_opts, &
            var%sim_opts, &
            var%opti_opts, &
            var%fcast_opts, &
            watershed_tree &
        )
    end subroutine

    subroutine model_load_from_toml(ptr, file_toml, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: file_toml(len1 + 1)

        type(model), pointer :: var
        character(len=len1) :: file_toml1

        call c_f_pointer(ptr, var)
        call copy_string_ctof(file_toml, file_toml1)
        call var%load_from_toml(file_toml1, var%error)
    end subroutine

    subroutine model_get_error(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(model), pointer :: var
        type(error_type), pointer :: var1

        call c_f_pointer(ptr, var)
        if (allocated(var%error)) then
            var1 => var%error
            ptr1 = c_loc(var1)
        else
            ptr1 = c_null_ptr
        endif
    end subroutine
end module