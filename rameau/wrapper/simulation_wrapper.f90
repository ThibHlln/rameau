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
module wrapper_simulation
    use iso_c_binding
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation
    use mod_utils_strings
    use mod_output_collection
    use mod_forecast_output_collection
    use mod_tree
    use mod_forecast_settings
    use mod_optimization_settings
    use mod_simulation_settings
    use mod_output_settings

    use mod_toml_utils
    use mod_io, only: create_directory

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
        deallocate(var%ptr)
        deallocate(var)
    end subroutine

    subroutine simulation_allocate_pointer(var, id, p)
        type(ptr_sim), pointer, intent(in) :: var
        integer(c_int), intent(in) :: id
        class(*), pointer, intent(inout) :: p

        if (id == 0) then
            allocate(input_collection :: p)
        else if (id == 1) then
            allocate(simulation_settings :: p)
        else if (id == 2) then
            allocate(output_settings :: p)
        else if (id == 3) then
            select type (sim => var%ptr)
            type is (forecast_simulation)
                allocate(forecast_settings :: p)
            end select
        else if (id == 4) then
            select type (sim => var%ptr)
            class is (opti_simulation)
                allocate(optimization_settings :: p)
            end select
        else if (id == 5) then
            allocate(output_collection :: p)
        else if (id == 6) then
            select type (sim => var%ptr)
            type is (forecast_simulation)
                allocate(forecast_output_collection :: p)
            end select
        else if (id == 7) then
            allocate(tree :: p)
        endif
    end subroutine

    subroutine simulation_get_pointer(ptr, ptr1, id) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1
        integer(c_int), intent(in) :: id

        type(ptr_sim), pointer :: var
        class(*), pointer :: p

        call c_f_pointer(ptr, var)

        call simulation_allocate_pointer(var, id, p)

        select type(p)
        type is (optimization_settings)
            select type (sim => var%ptr)
            class is (opti_simulation)
                p => sim%opt
                ptr1 = c_loc(p)
            end select
        type is (simulation_settings)
            p => var%ptr%sim_opts
            ptr1 = c_loc(p)
        type is (forecast_settings)
            select type (sim => var%ptr)
            type is (forecast_simulation)
                p => sim%fcast
                ptr1 = c_loc(p)
            end select
        type is (output_settings)
            p => var%ptr%output_opts
            ptr1 = c_loc(p)
        type is (tree)
            p => var%ptr%watershed_tree
            ptr1 = c_loc(p)
        type is (input_collection)
            p => var%ptr%inputc
            ptr1 = c_loc(p)
        type is (output_collection)
            p => var%ptr%outputc
            ptr1 = c_loc(p)
        type is (forecast_output_collection)
            select type (sim => var%ptr)
            type is (forecast_simulation)
                p => sim%fcast_outputc
                ptr1 = c_loc(p)
            end select
        end select
    end subroutine

    subroutine simulation_run(ptr, istart, iend, update_parameter) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: istart
        integer(c_int), intent(in) :: iend
        logical(c_bool), intent(in) :: update_parameter

        type(ptr_sim), pointer :: var

        call c_f_pointer(ptr, var)
        var%ptr%local_run => local_run_standard
        if (update_parameter) then
            call var%ptr%init_parameters()
        end if
        call var%ptr%run_strahler(istart, iend)
    end subroutine

    subroutine simulation_watertable_simulation(ptr, istep) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: istep

        type(ptr_sim), pointer :: var
        integer :: ibas

        call c_f_pointer(ptr, var)

        do ibas = 1, var%ptr%watershed_tree%nwatershed
            associate( &
                nres => var%ptr%watershed_tree%watersheds(ibas)%gw%observed_reservoir &
            )
            var%ptr%outputc%gw_state(nres)%data(istep, ibas) = var%ptr%watershed_tree%watersheds(ibas)%gw%res(nres)%h
            call var%ptr%watertable_simulation(istep, ibas)
            end associate
        end do

    end subroutine

    subroutine simulation_get_states(ptr, ptr1, istep) bind(c)
        ! simulation => states
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1
        integer(c_int), intent(in) :: istep

        type(ptr_sim), pointer :: var
        type(states_collection), pointer :: var1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var1%allocate_states( &
            var%ptr%watershed_tree%nwatershed, &
            var%ptr%watershed_tree%ngw_reservoir, &
            var%ptr%watershed_tree%nmax_conc, &
            var%ptr%watershed_tree%nmax_prop &
        )
        call var%ptr%get_states(var1, istep)
    end subroutine

    subroutine simulation_set_states(ptr, ptr1, istep, only_levels) bind(c)
        ! states => simulation
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1
        integer(c_int), intent(in) :: istep
        logical(c_bool), intent(in) :: only_levels

        type(ptr_sim), pointer :: var
        type(states_collection), pointer :: var1

        type(states_collection) :: var2


        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, var1)
        call var2%allocate_states( &
            var%ptr%watershed_tree%nwatershed, &
            var%ptr%watershed_tree%ngw_reservoir, &
            var%ptr%watershed_tree%nmax_conc, &
            var%ptr%watershed_tree%nmax_prop &
        )
        call var2%set_from_another_states(var1)
        call var%ptr%set_states(var2, istep, logical(only_levels))
    end subroutine

    subroutine simulation_get_flow_local_size(ptr, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: d(2)

        type(ptr_sim), pointer :: var

        call c_f_pointer(ptr, var)
        if (allocated(var%ptr%flow_local)) then
            d(:) = shape(var%ptr%flow_local)
        else
            d(:) = 0
        endif
    end subroutine

    subroutine simulation_get_flow_local(ptr, d, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        real(c_float), intent(out) :: val(d(1), d(2))

        type(ptr_sim), pointer :: var

        call c_f_pointer(ptr, var)

        if (allocated(var%ptr%flow_local)) then
            val(:, :) = var%ptr%flow_local(:, :)
        endif
    end subroutine

    subroutine simulation_dump_to_toml(ptr, file_toml, len1, ptr_opt, ptr_for) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: file_toml(len1 + 1)
        type(c_ptr), intent(in) :: ptr_opt
        type(c_ptr), intent(in) :: ptr_for

        type(ptr_sim), pointer :: var
        type(optimization_settings), pointer :: var_opt
        type(forecast_settings), pointer :: var_for
        character(len=len1) :: file_toml1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr_opt, var_opt)
        call c_f_pointer(ptr_for, var_for)
        call copy_string_ctof(file_toml, file_toml1)
        call to_toml( &
            file_toml1, &
            var%ptr%inputc%filenames, &
            var%ptr%inputc%fmt, &
            var%ptr%output_opts, &
            var%ptr%sim_opts, &
            var_opt, &
            var_for, &
            var%ptr%watershed_tree, &
            var%ptr%error &
        )
    end subroutine

    subroutine simulation_write_outputs( &
        ptr, dir, len1, ptr_opt, ptr_for, ptr_output &
    ) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: dir(len1 + 1)
        type(c_ptr), intent(in) :: ptr_opt
        type(c_ptr), intent(in) :: ptr_for
        type(c_ptr), intent(in) :: ptr_output
    
        type(ptr_sim), pointer :: var
        type(optimization_settings), pointer :: var_opt
        type(forecast_settings), pointer :: var_for
        type(output_settings), pointer :: var_output
        character(len=len1) :: dir1

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr_opt, var_opt)
        call c_f_pointer(ptr_for, var_for)
        call c_f_pointer(ptr_output, var_output)
        call copy_string_ctof(dir, dir1)

        select type(sim => var%ptr)
        type is (simulation)
            call sim%write_simulation_outputs( &
                dir1, var_opt, var_for, sim%error, var_output &
            )
        type is (opti_simulation)
            call sim%write_simulation_outputs( &
                dir1, var_opt, var_for, sim%error, var_output  &
            )
            call sim%write_opti_simulation_outputs(dir1)
        type is (forecast_simulation)
            call sim%write_forecast_simulation_outputs(dir1, sim%error)
        end select
    end subroutine

    subroutine simulation_get_error(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(ptr_sim), pointer :: var
        type(toml_error), pointer :: var1

        call c_f_pointer(ptr, var)
        if (allocated(var%ptr%error)) then
            var1 => var%ptr%error
            ptr1 = c_loc(var1)
        else
            ptr1 = c_null_ptr
        endif
    end subroutine
end module