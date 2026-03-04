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
module wrapper_ftopy
    use iso_c_binding

    use datetime_module
    use tomlf_error, only: toml_error

    use mod_simulation, only: simulation
    use mod_opti_simulation, only: opti_simulation
    use mod_forecast_simulation, only: forecast_simulation
    use mod_parameter, only: parameter
    use mod_correction, only: correction
    use mod_degree_day, only: degree_day
    use mod_files, only: files, array_string
    use mod_forecast_parameter, only: forecast_parameter
    use mod_forecast_correction, only: forecast_correction
    use mod_output_settings, only: output_settings
    use mod_overflow, only: overflow
    use mod_snow_correction, only: snow_correction
    use mod_storage, only: storage
    use mod_groundwater_reservoir, only: groundwater_reservoir
    use mod_spinup_settings, only: spinup_settings
    use mod_meteo, only: meteo
    use mod_river, only: river
    use mod_snow_reservoir, only: snow_reservoir
    use mod_forecast_settings, only: forecast_settings
    use mod_input_format, only: input_format
    use mod_simulation_settings, only: simulation_settings
    use mod_optimization_settings, only: optimization_settings
    use mod_metrics, only: metrics_riverflow, metrics_groundwater
    use mod_states, only: states
    use mod_pumping_reservoir, only: pumping_reservoir
    use mod_pumping, only: pumping
    use mod_influence, only: influence
    use mod_thornthwaite_reservoir, only: thornthwaite_reservoir
    use mod_edijatno_reservoir, only: edijatno_reservoir
    use mod_transfer_reservoir, only: transfer_reservoir
    use mod_groundwater, only: groundwater
    use mod_watershed, only: watershed
    use mod_tree, only: tree
    use mod_input, only: input
    use mod_output, only: output
    use mod_states_collection, only: states_collection
    use mod_input_collection, only: input_collection
    use mod_forecast_output_collection, only: forecast_output_collection
    use mod_output_collection, only: output_collection
    use mod_model, only: model

    use mod_utils_strings

    implicit none
  
    public

    type :: ptr_sim
        class(simulation), allocatable :: ptr
    end type

    private :: set_input

contains

    subroutine wrapper_allocate_pointer(ptr, ptr_id)
        class(*), pointer, intent(inout) :: ptr
        integer(c_int), intent(in) :: ptr_id

        select case(ptr_id)
        case(0)
            allocate(ptr_sim::ptr)
        case(1)
            allocate(ptr_sim::ptr)
        case(2)
            allocate(ptr_sim::ptr)
        case(3)
            allocate(parameter::ptr)
        case(4)
            allocate(correction::ptr)
        case(5)
            allocate(degree_day::ptr)
        case(6)
            allocate(files::ptr)
        case(7)
            allocate(forecast_parameter::ptr)
        case(8)
            allocate(forecast_correction::ptr)
        case(9)
            allocate(output_settings::ptr)
        case(10)
            allocate(overflow::ptr)
        case(11)
            allocate(snow_correction::ptr)
        case(12)
            allocate(storage::ptr)
        case(13)
            allocate(datetime::ptr)
        case(14)
            allocate(groundwater_reservoir::ptr)
        case(15)
            allocate(spinup_settings::ptr)
        case(16)
            allocate(meteo::ptr)
        case(17)
            allocate(river::ptr)
        case(18)
            allocate(snow_reservoir::ptr)
        case(19)
            allocate(forecast_settings::ptr)
        case(20)
            allocate(input_format::ptr)
        case(21)
            allocate(simulation_settings::ptr)
        case(22)
            allocate(optimization_settings::ptr)
        case(23)
            allocate(metrics_groundwater::ptr)
        case(24)
            allocate(metrics_riverflow::ptr)
        case(25)
            allocate(states::ptr)
        case(26)
            allocate(pumping_reservoir::ptr)
        case(27)
            allocate(pumping::ptr)
        case(28)
            allocate(thornthwaite_reservoir::ptr)
        case(29)
            allocate(edijatno_reservoir::ptr)
        case(30)
            allocate(transfer_reservoir::ptr)
        case(31)
            allocate(groundwater::ptr)
        case(32)
            allocate(watershed::ptr)
        case(33)
            allocate(toml_error::ptr)
        case(34)
            allocate(tree::ptr)
        case(35)
            allocate(input::ptr)
        case(36)
            allocate(output::ptr)
        case(37)
            allocate(states_collection::ptr)
        case(38)
            allocate(input_collection::ptr)
        case(39)
            allocate(forecast_output_collection::ptr)
        case(40)
            allocate(output_collection::ptr)
        case(41)
            allocate(model::ptr)
        case(42)
            allocate(array_string::ptr)
        case(43)
            allocate(influence::ptr)
        end select
    end subroutine
  
    subroutine wrapper_alloc(ptr, ptr_id) bind(c)
        type(c_ptr), intent(out) :: ptr
        integer(c_int), intent(in) :: ptr_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)

        select type(var)
        type is (ptr_sim)
            select case(ptr_id)
            case(0)
                allocate(simulation::var%ptr)
            case(1)
                allocate(opti_simulation::var%ptr)
            case(2)
                allocate(forecast_simulation::var%ptr)
            end select
            ptr = c_loc(var)
        type is (parameter)
            ptr = c_loc(var)
        type is (correction)
            ptr = c_loc(var)
        type is (degree_day)
            ptr = c_loc(var)
        type is (files)
            ptr = c_loc(var)
        type is (forecast_parameter)
            ptr = c_loc(var)
        type is (forecast_correction)
            ptr = c_loc(var)
        type is (output_settings)
            ptr = c_loc(var)
        type is (overflow)
            ptr = c_loc(var)
        type is (snow_correction)
            ptr = c_loc(var)
        type is (storage)
            ptr = c_loc(var)
        type is (datetime)
            ptr = c_loc(var)
        type is (groundwater_reservoir)
            ptr = c_loc(var)
        type is (spinup_settings)
            ptr = c_loc(var)
        type is (meteo)
            ptr = c_loc(var)
        type is (river)
            ptr = c_loc(var)
        type is (snow_reservoir)
            ptr = c_loc(var)
        type is (forecast_settings)
            var%forecast = .false.
            ptr = c_loc(var)
        type is (input_format)
            ptr = c_loc(var)
        type is (simulation_settings)
            ptr = c_loc(var)
        type is (optimization_settings)
            ptr = c_loc(var)
        type is (metrics_groundwater)
            ptr = c_loc(var)
        type is (metrics_riverflow)
            ptr = c_loc(var)
        type is (states)
            ptr = c_loc(var)
        type is (pumping_reservoir)
            ptr = c_loc(var)
        type is (pumping)
            ptr = c_loc(var)
        type is (thornthwaite_reservoir)
            ptr = c_loc(var)
        type is (edijatno_reservoir)
            ptr = c_loc(var)
        type is (transfer_reservoir)
            ptr = c_loc(var)
        type is (groundwater)
            ptr = c_loc(var)
        type is (watershed)
            ptr = c_loc(var)
        type is (toml_error)
            ptr = c_loc(var)
        type is (tree)
            ptr = c_loc(var)
        type is (input)
            ptr = c_loc(var)
        type is (output)
            ptr = c_loc(var)
        type is (states_collection)
            ptr = c_loc(var)
        type is (input_collection)
            ptr = c_loc(var)
        type is (forecast_output_collection)
            ptr = c_loc(var)
        type is (output_collection)
            ptr = c_loc(var)
        type is (model)
            ptr = c_loc(var)
        type is (array_string)
            ptr = c_loc(var)
        type is (influence)
            ptr = c_loc(var)
        end select
    end subroutine

    subroutine wrapper_dealloc(ptr, ptr_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (ptr_sim)
            call c_f_pointer(ptr, var)
            deallocate(var%ptr)
            ! Place deallocate here for each type to really deallocate memory
            deallocate(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (correction)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (degree_day)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (files)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (forecast_parameter)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (forecast_correction)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (output_settings)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (overflow)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (snow_correction)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (storage)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (datetime)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (groundwater_reservoir)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (spinup_settings)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (meteo)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (river)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (snow_reservoir)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (input_format)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (simulation_settings)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (metrics_groundwater)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (metrics_riverflow)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (states)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (pumping_reservoir)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (pumping)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (thornthwaite_reservoir)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (edijatno_reservoir)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (transfer_reservoir)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (groundwater)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (watershed)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (toml_error)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (tree)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (input)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (output)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (states_collection)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (input_collection)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (forecast_output_collection)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (output_collection)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (model)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (array_string)
            call c_f_pointer(ptr, var)
            deallocate(var)
        type is (influence)
            call c_f_pointer(ptr, var)
            deallocate(var)
        end select
    end subroutine

    subroutine wrapper_set_float(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        real(c_float), intent(in) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%value = val
            case(1)
                var%lower = val
            case(2)
                var%upper = val
            end select
        type is (forecast_parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%halflife = val
            end select
        type is (groundwater_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%h = val
            end select
        type is (river)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%area_corr = val
            case(1)
                var%area_cum = val
            case(2)
                var%weight = val
            end select
        type is (snow_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%h = val
            case(1)
                var%r = val
            end select
        type is (metrics_groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%nse = val
            end select
        type is (metrics_riverflow)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%nse = val
            case(1)
                var%kge = val
            case(2)
                var%kge_2012 = val
            case(3)
                var%nse_sqrt = val
            case(4)
                var%kge_sqrt = val
            case(5)
                var%kge_2012_sqrt = val
            case(6)
                var%nse_log = val
            case(7)
                var%kge_log = val
            case(8)
                var%kge_2012_log = val
            case(9)
                var%ratio = val
            end select
        type is (states)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%h_thornthwaite = val
            case(1)
                var%h_edijatno = val
            case(2)
                var%h_transfer = val
            case(3)
                var%h_snow = val
            case(4)
                var%r_snow = val
            case(5)
                var%h_pump_riv = val
            case(6)
                var%h_pump_gw = val
            case(7)
                var%gm_pump_riv = val
            case(8)
                var%gm_pump_gw = val
            end select
        type is (thornthwaite_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%sw = val
            end select
        type is (edijatno_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%sw = val
            end select
        type is (transfer_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%h = val
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%weight = val
            end select
        type is (input)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%nodata = val
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_float(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        real(c_float), intent(out) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%value
            case(1)
                val = var%lower
            case(2)
                val = var%upper
            end select
        type is (forecast_parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%halflife
            end select
        type is (groundwater_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%h
            end select
        type is (river)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%area_corr
            case(1)
                val = var%area_cum
            case(2)
                val = var%weight
            end select
        type is (snow_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%h
            case(1)
                val = var%r
            end select
        type is (metrics_groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%nse
            end select
        type is (metrics_riverflow)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%nse
            case(1)
                val = var%kge
            case(2)
                val = var%kge_2012
            case(3)
                val = var%nse_sqrt
            case(4)
                val = var%kge_sqrt
            case(5)
                val = var%kge_2012_sqrt
            case(6)
                val = var%nse_log
            case(7)
                val = var%kge_log
            case(8)
                val = var%kge_2012_log
            case(9)
                val = var%ratio
            end select
        type is (states)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%h_thornthwaite
            case(1)
                val = var%h_edijatno
            case(2)
                val = var%h_transfer
            case(3)
                val = var%h_snow
            case(4)
                val = var%r_snow
            case(5)
                val = var%h_pump_riv
            case(6)
                val = var%h_pump_gw
            case(7)
                val = var%gm_pump_riv
            case(8)
                val = var%gm_pump_gw
            end select
        type is (thornthwaite_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%sw
            end select
        type is (edijatno_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%sw
            end select
        type is (transfer_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%h
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%weight
            end select
        type is (input)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%nodata
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_int(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%sameas = val
            end select
        type is (spinup_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%cycles = val
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call var%scope%init_from_sec(val)
            end select
        type is (input_format)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call var%tstep%init_from_sec(val)
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%maxit = val
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%observed_reservoir = val
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%id_watershed = val
            case(1)
                var%strahler_order = val
            end select
        type is (toml_error)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%stat = val
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_int(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(out) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%sameas
            end select
        type is (spinup_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%cycles
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%scope%delta_sec
            end select
        type is (input_format)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%tstep%delta_sec
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%maxit
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%observed_reservoir
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%id_watershed
            case(1)
                val = var%strahler_order
            end select
        type is (toml_error)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%stat
            end select
        type is (ptr_sim)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                select type (sim => var%ptr)
                class is (simulation)
                    val = sim%ntimestep
                end select
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_bool(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        logical(c_bool), intent(in) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%opti = val
            end select
        type is (output_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%budget = val
            case(1)
                var%metrics = val
            case(2)
                var%parameters = val
            case(3)
                var%states = val
            case(4)
                var%toml = val
            end select
        type is (storage)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%regression = val
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%quantiles_output = val
            case(1)
                var%norain = val
            end select
        type is (input_format)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%meteo_files = val
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%verbose = val
            end select
        type is (edijatno_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%pet_decrease = val
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%is_confluence = val
            case(1)
                var%unit_time_step = val
            end select
        type is (forecast_parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%halflife_estimation = val
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%direct_pumping = val
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_bool(ptr, ptr_id, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        logical(c_bool), intent(out) :: val
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%opti
            end select
        type is (output_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%budget
            case(1)
                val = var%metrics
            case(2)
                val = var%parameters
            case(3)
                val = var%states
            case(4)
                val = var%toml
            end select
        type is (storage)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%regression
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%quantiles_output
            case(1)
                val = var%norain
            end select
        type is (input_format)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%meteo_files
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%verbose
            end select
        type is (edijatno_reservoir)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%pet_decrease
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%is_confluence
            case(1)
                val = var%unit_time_step
            end select
        type is (forecast_parameter)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%halflife_estimation
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val = var%direct_pumping
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_derived_type(ptr, ptr_id, val, val_ptr_id, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        type(c_ptr), intent(in) :: val
        integer(c_int), intent(in) :: val_ptr_id
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var
        class(*), pointer :: var_val

        call wrapper_allocate_pointer(var, ptr_id)
        call wrapper_allocate_pointer(var_val, val_ptr_id)

        select type(var)
        type is (correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%area = var_val
                case(1)
                    var%pet = var_val
                case(2)
                    var%rainfall = var_val
                end select
            end select
        type is (degree_day)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%temperature = var_val
                case(1)
                    var%coefficient = var_val
                end select
            end select
        type is (forecast_correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (forecast_parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%river = var_val
                case(1)
                    var%groundwater = var_val
                end select
            end select
        type is (overflow)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%threshold = var_val
                case(1)
                    var%halflife%time = var_val
                end select
            end select
        type is (snow_correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%rainfall_melting = var_val
                case(1)
                    var%evaporation = var_val
                case(2)
                    var%temperature = var_val
                end select
            end select
        type is (storage)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%coefficient = var_val
                end select
            end select
        type is (groundwater_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%halflife%tbaseflow = var_val
                case(1)
                    var%halflife%tdrain = var_val
                case(2)
                    var%exchanges = var_val
                end select
            type is (overflow)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%overflow = var_val
                end select
            end select
        type is (spinup_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    call var%starting_date%init(var_val)
                case(1)
                    call var%ending_date%init(var_val)
                end select
            end select
        type is (river)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%area = var_val
                    var%area%bounds = .false.
                case(1)
                    var%exchange_riverflow = var_val
                    var%exchange_riverflow%bounds = .false.
                case(2)
                    var%concentration%time = var_val
                case(3)
                    var%propagation%time = var_val
                end select
            end select
        type is (snow_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%max_retention = var_val
                case(1)
                    var%soil_melting = var_val
                end select
            type is (degree_day)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%degree_day = var_val
                end select
            type is (snow_correction)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%correction = var_val
                end select
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    call var%emission_date%init(var_val)
                case(1)
                    call var%pumping_date%init(var_val)
                end select
            end select
        type is (input_format)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    call var%starting_date%init(var_val)
                end select
            end select
        type is (simulation_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    call var%starting_date%init(var_val)
                end select
            type is (spinup_settings)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%spinup_opts = var_val
                end select
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    call var%starting_date%init(var_val)
                case(1)
                    call var%ending_date%init(var_val)
                end select
            end select
        type is (pumping_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%halflife_rise%time = var_val
                case(1)
                    var%halflife_fall%time = var_val
                case(2)
                    var%coefficient = var_val
                    var%coefficient%bounds = .false.
                end select
            end select
        type is (pumping)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (pumping_reservoir)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%gw = var_val
                case(1)
                    var%river = var_val
                end select
            end select
        type is (thornthwaite_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%capacity = var_val
                end select
            end select
        type is (edijatno_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%capacity = var_val
                end select
            end select
        type is (transfer_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%runoffseepage = var_val
                case(1)
                    var%halflife%time = var_val
                end select
            type is (overflow)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%overflow = var_val
                end select
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%base_level = var_val
                end select
            type is (storage)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%storage = var_val
                end select
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (forecast_correction)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%forecast = var_val
                end select
            type is (river)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%river = var_val
                end select
            type is (correction)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%correction = var_val
                end select
            type is (thornthwaite_reservoir)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%thornthwaite = var_val
                end select
            type is (edijatno_reservoir)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%edijatno = var_val
                end select
            type is (transfer_reservoir)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%transfer = var_val
                end select
            type is (snow_reservoir)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%snow = var_val
                end select
            type is (pumping)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%pumping = var_val
                end select
            type is (influence)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%influences = var_val
                end select
            type is (groundwater)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%gw = var_val
                end select
            type is (meteo)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%meteo = var_val
                end select
            end select
        type is (input_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (input)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    call set_input(var%rainfall, var_val)
                case(1)
                    call set_input(var%pet, var_val)
                case(2)
                    call set_input(var%temperature, var_val)
                case(3)
                    call set_input(var%snow, var_val)
                case(4)
                    var%riverobs = var_val
                case(5)
                    var%groundwaterobs = var_val
                case(6)
                    var%riverpumping = var_val
                case(7)
                    var%groundwaterpumping = var_val
                end select
            type is (input_format)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%fmt = var_val
                end select
            type is (files)
                call c_f_pointer(val, var_val)
                select case(val_id)
                case(0)
                    var%filenames = var_val
                end select
            end select
        type is (model)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (tree)
                call c_f_pointer(val, var_val)
                var%watershed_tree = var_val
            type is (input_collection)
                call c_f_pointer(val, var_val)
                if (.not. allocated(var_val%snow)) then
                    allocate(input::var_val%snow)
                endif

                if (.not. allocated(var_val%temperature)) then
                    allocate(input::var_val%temperature)
                endif

                var%inputc = var_val
                var%inputc%nwatershed = var%watershed_tree%nwatershed
                call var%inputc%check_watershed_size(var%error)
                if (allocated(var%error)) return

                call var%inputc%check_required_field(var%error)
                if (allocated(var%error)) return

                call var%inputc%check_meteo_size(var%error)
                if (allocated(var%error)) return
            type is (optimization_settings)
                call c_f_pointer(val, var_val)
                var%opti_opts = var_val
            type is (simulation_settings)
                call c_f_pointer(val, var_val)
                var%sim_opts = var_val
            type is (forecast_settings)
                call c_f_pointer(val, var_val)
                var%fcast_opts = var_val
            type is (output_settings)
                call c_f_pointer(val, var_val)
                var%output_opts = var_val
            type is (states_collection)
                call c_f_pointer(val, var_val)
                var%init_statesc = var_val
            end select
        end select
        deallocate(var)
        deallocate(var_val)
    end subroutine

    subroutine set_input(val, val1)
        class(input), allocatable, intent(inout) :: val
        type(input), intent(in) :: val1

        if (allocated(val)) deallocate(val)
        allocate(input::val)

        select type(q => val)
        type is (input)
            q = val1
        end select
    end subroutine

    subroutine wrapper_get_derived_type(ptr, ptr_id, val, val_ptr_id, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        type(c_ptr), intent(out) :: val
        integer(c_int), intent(in) :: val_ptr_id
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var
        class(*), pointer :: var_val

        call wrapper_allocate_pointer(var, ptr_id)
        call wrapper_allocate_pointer(var_val, val_ptr_id)

        select type(var)
        type is (correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%area
                case(1)
                    var_val => var%pet
                case(2)
                    var_val => var%rainfall
                end select
                val = c_loc(var_val)
            end select
        type is (degree_day)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%temperature
                case(1)
                    var_val => var%coefficient
                end select
                val = c_loc(var_val)
            end select
        type is (forecast_correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (forecast_parameter)
                select case(val_id)
                case(0)
                    var_val => var%river
                case(1)
                    var_val => var%groundwater
                end select
                val = c_loc(var_val)
            end select
        type is (overflow)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%threshold
                case(1)
                    var_val => var%halflife%time
                end select
                val = c_loc(var_val)
            end select
        type is (snow_correction)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%rainfall_melting
                case(1)
                    var_val => var%evaporation
                case(2)
                    var_val => var%temperature
                end select
                val = c_loc(var_val)
            end select
        type is (storage)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%coefficient
                end select
                val = c_loc(var_val)
            end select
        type is (groundwater_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%halflife%tbaseflow
                case(1)
                    var_val => var%halflife%tdrain
                case(2)
                    var_val => var%exchanges
                end select
                val = c_loc(var_val)
            type is (overflow)
                select case(val_id)
                case(0)
                    var_val => var%overflow
                end select
                val = c_loc(var_val)
            end select
        type is (spinup_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                select case(val_id)
                case(0)
                    var_val => var%starting_date%date
                case(1)
                    var_val => var%ending_date%date
                end select
                val = c_loc(var_val)
            end select
        type is (river)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%area
                case(1)
                    var_val => var%exchange_riverflow
                case(2)
                    var_val => var%concentration%time
                case(3)
                    var_val => var%propagation%time
                end select
                val = c_loc(var_val)
            end select
        type is (snow_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%max_retention
                case(1)
                    var_val => var%soil_melting
                end select
                val = c_loc(var_val)
            type is (degree_day)
                select case(val_id)
                case(0)
                    var_val => var%degree_day
                end select
                val = c_loc(var_val)
            type is (snow_correction)
                select case(val_id)
                case(0)
                    var_val => var%correction
                end select
                val = c_loc(var_val)
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                select case(val_id)
                case(0)
                    var_val => var%emission_date%date
                case(1)
                    var_val => var%pumping_date%date
                end select
                val = c_loc(var_val)
            end select
        type is (input_format)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                select case(val_id)
                case(0)
                    var_val => var%starting_date%date
                end select
                val = c_loc(var_val)
            end select
        type is (simulation_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                select case(val_id)
                case(0)
                    var_val => var%starting_date%date
                end select
                val = c_loc(var_val)
            type is (spinup_settings)
                select case(val_id)
                case(0)
                    var_val => var%spinup_opts
                end select
                val = c_loc(var_val)
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                select case(val_id)
                case(0)
                    var_val => var%starting_date%date
                case(1)
                    var_val => var%ending_date%date
                end select
                val = c_loc(var_val)
            end select
        type is (pumping_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%halflife_rise%time
                case(1)
                    var_val => var%halflife_fall%time
                case(2)
                    var_val => var%coefficient
                end select
                val = c_loc(var_val)
            end select
        type is (pumping)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (pumping_reservoir)
                select case(val_id)
                case(0)
                    var_val => var%gw
                case(1)
                    var_val => var%river
                end select
                val = c_loc(var_val)
            end select
        type is (thornthwaite_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%capacity
                end select
                val = c_loc(var_val)
            end select
        type is (edijatno_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%capacity
                end select
                val = c_loc(var_val)
            end select
        type is (transfer_reservoir)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%runoffseepage
                case(1)
                    var_val => var%halflife%time
                end select
                val = c_loc(var_val)
            type is (overflow)
                select case(val_id)
                case(0)
                    var_val => var%overflow
                end select
                val = c_loc(var_val)
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (parameter)
                select case(val_id)
                case(0)
                    var_val => var%base_level
                end select
                val = c_loc(var_val)
            type is (storage)
                select case(val_id)
                case(0)
                    var_val => var%storage
                end select
                val = c_loc(var_val)
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (forecast_correction)
                select case(val_id)
                case(0)
                    var_val => var%forecast
                end select
                val = c_loc(var_val)
            type is (river)
                select case(val_id)
                case(0)
                    var_val => var%river
                end select
                val = c_loc(var_val)
            type is (correction)
                select case(val_id)
                case(0)
                    var_val => var%correction
                end select
                val = c_loc(var_val)
            type is (thornthwaite_reservoir)
                select case(val_id)
                case(0)
                    var_val => var%thornthwaite
                end select
                val = c_loc(var_val)
            type is (edijatno_reservoir)
                select case(val_id)
                case(0)
                    var_val => var%edijatno
                end select
                val = c_loc(var_val)
            type is (transfer_reservoir)
                select case(val_id)
                case(0)
                    var_val => var%transfer
                end select
                val = c_loc(var_val)
            type is (snow_reservoir)
                select case(val_id)
                case(0)
                    var_val => var%snow
                end select
                val = c_loc(var_val)
            type is (pumping)
                select case(val_id)
                case(0)
                    var_val => var%pumping
                end select
                val = c_loc(var_val)
            type is (influence)
                select case(val_id)
                case(0)
                    var_val => var%influences
                end select
                val = c_loc(var_val)
            type is (groundwater)
                select case(val_id)
                case(0)
                    var_val => var%gw
                end select
                val = c_loc(var_val)
            type is (meteo)
                select case(val_id)
                case(0)
                    var_val => var%meteo
                end select
                val = c_loc(var_val)
            end select
        type is (input_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (input)
                select case(val_id)
                case(0)
                    if (.not. allocated(var%rainfall)) allocate(input::var%rainfall)
                    var_val => var%rainfall
                case(1)
                    if (.not. allocated(var%pet)) allocate(input::var%pet)
                    var_val => var%pet
                case(2)
                    if (.not. allocated(var%temperature)) allocate(input::var%temperature)
                    var_val => var%temperature
                case(3)
                    if (.not. allocated(var%snow)) allocate(input::var%snow)
                    var_val => var%snow
                case(4)
                    var_val => var%riverobs
                case(5)
                    var_val => var%groundwaterobs
                case(6)
                    var_val => var%riverpumping
                case(7)
                    var_val => var%groundwaterpumping
                end select
                val = c_loc(var_val)
            type is (input_format)
                select case(val_id)
                case(0)
                    var_val => var%fmt
                end select
                val = c_loc(var_val)
            type is (files)
                select case(val_id)
                case(0)
                    var_val => var%filenames
                end select
                val = c_loc(var_val)
            type is (toml_error)
                select case(val_id)
                case(0)
                    if (.not. allocated(var%error)) then
                        allocate(var%error)
                        var%error%stat = 0.0
                    endif
                    var_val => var%error
                end select
                val = c_loc(var_val)
            end select
        type is (output_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (output)
                select case(val_id)
                case(0)
                    var_val => var%riverflow
                case(1)
                    var_val => var%watertable
                case(2)
                    var_val => var%rainfall
                case(3)    
                    var_val => var%snow
                case(4)
                    var_val => var%pet
                case(5)
                    var_val => var%upet
                case(6)
                    var_val => var%aet
                case(7)
                    var_val => var%total_runoff
                case(8)
                    var_val => var%h_snow
                case(9)
                    var_val => var%r_snow
                case(10)
                    var_val => var%h_thorn
                case(11)
                    var_val => var%h_prog
                case(12)
                    var_val => var%runoff
                case(13)
                    var_val => var%runoff_overflow
                case(14)
                    var_val => var%seepage
                case(15)
                    var_val => var%h_soil
                case(16)
                    var_val => var%riverflow_local
                case(17)
                    var_val => var%riverpump_deficit
                case(18)
                    var_val => var%gw_unmet_pump
                end select
                val = c_loc(var_val)
            type is (states_collection)
                select case(val_id)
                case(0)
                    var_val => var%final_states
                end select
                val = c_loc(var_val)
            end select
        type is (model)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (optimization_settings)
                var_val => var%opti_opts
                val = c_loc(var_val)
            type is (simulation_settings)
                var_val => var%sim_opts
                val = c_loc(var_val)
            type is (forecast_settings)
                var_val => var%fcast_opts
                val = c_loc(var_val)
            type is (output_settings)
                var_val => var%output_opts
                val = c_loc(var_val)
            type is (tree)
                var_val => var%watershed_tree
                val = c_loc(var_val)
            type is (states_collection)
                var_val => var%init_statesc
                val = c_loc(var_val)
            type is (input_collection)
                var_val => var%inputc
                val = c_loc(var_val)
            type is (toml_error)
                if (.not. allocated(var%error)) then
                    allocate(var%error)
                    var%error%stat = 0.0
                endif
                var_val => var%error
                val = c_loc(var_val)
            end select
        type is (ptr_sim)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (optimization_settings)
                select type (sim => var%ptr)
                class is (opti_simulation)
                    var_val => sim%opt
                    val = c_loc(var_val)
                end select
            type is (simulation_settings)
                var_val => var%ptr%sim_opts
                val = c_loc(var_val)
            type is (forecast_settings)
                select type (sim => var%ptr)
                type is (forecast_simulation)
                    var_val => sim%fcast
                    val = c_loc(var_val)
                end select
            type is (output_settings)
                var_val => var%ptr%output_opts
                val = c_loc(var_val)
            type is (tree)
                var_val => var%ptr%watershed_tree
                val = c_loc(var_val)
            type is (input_collection)
                var_val => var%ptr%inputc
                val = c_loc(var_val)
            type is (output_collection)
                var_val => var%ptr%outputc
                val = c_loc(var_val)
            type is (forecast_output_collection)
                select type (sim => var%ptr)
                type is (forecast_simulation)
                    var_val => sim%fcast_outputc
                    val = c_loc(var_val)
                end select
            type is (toml_error)
                if (.not. allocated(var%ptr%error)) then
                    allocate(var%ptr%error)
                    var%ptr%error%stat = 0.0
                endif
                var_val => var%ptr%error
                val = c_loc(var_val)
            end select
        end select
        deallocate(var)
        deallocate(var_val)
    end subroutine

    subroutine wrapper_set_string(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        character(c_char), intent(in) :: val(val_len + 1)
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var
        character(:), allocatable :: a

        allocate(character(val_len)::a)
        call copy_string_ctof(val, a)

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (files)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%rainfall = a
            case(1)
                var%pet = a
            case(2)
                var%snow = a
            case(3)
                var%temperature = a
            case(4)
                var%tree = a
            case(5)
                var%riverobs = a
            case(6)
                var%riverpumping = a
            case(7)
                var%groundwaterobs = a
            case(8)
                var%groundwaterpumping = a
            case(9)
                var%states = a
            end select
        type is (array_string)
            call c_f_pointer(ptr, var)
            var%txt = a
        type is (overflow)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%loss = a
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%correction = a
            end select
        type is (simulation_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%name = a
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%transformation = a
            case(1)
                var%objective_function = a
            case(2)
                var%method = a
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%name = a
            end select
        type is (toml_error)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                var%message = a
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_string(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        character(c_char), intent(out) :: val(val_len + 1)
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (files)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call copy_string_ftoc(var%rainfall, val)
            case(1)
                call copy_string_ftoc(var%pet, val)
            case(2)
                call copy_string_ftoc(var%snow, val)
            case(3)
                call copy_string_ftoc(var%temperature, val)
            case(4)
                call copy_string_ftoc(var%tree, val)
            case(5)
                call copy_string_ftoc(var%riverobs, val)
            case(6)
                call copy_string_ftoc(var%riverpumping, val)
            case(7)
                call copy_string_ftoc(var%groundwaterobs, val)
            case(8)
                call copy_string_ftoc(var%groundwaterpumping, val)
            case(9)
                call copy_string_ftoc(var%states, val)
            end select
        type is (array_string)
            call c_f_pointer(ptr, var)
            call copy_string_ftoc(var%txt, val)
        type is (overflow)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call copy_string_ftoc(var%loss, val)
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call copy_string_ftoc(var%correction, val)
            end select
        type is (simulation_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call copy_string_ftoc(var%name, val)
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call copy_string_ftoc(var%transformation, val)
            case(1)
                call copy_string_ftoc(var%objective_function, val)
            case(2)
                call copy_string_ftoc(var%method, val)
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call copy_string_ftoc(var%name, val)
            end select
        type is (toml_error)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                call copy_string_ftoc(var%message, val)
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_string_size(ptr, ptr_id, val_len, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(out) :: val_len
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (files)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = len(var%rainfall)
            case(1)
                val_len = len(var%pet)
            case(2)
                val_len = len(var%snow)
            case(3)
                val_len = len(var%temperature)
            case(4)
                val_len = len(var%tree)
            case(5)
                val_len = len(var%riverobs)
            case(6)
                val_len = len(var%riverpumping)
            case(7)
                val_len = len(var%groundwaterobs)
            case(8)
                val_len = len(var%groundwaterpumping)
            case(9)
                val_len = len(var%states)
            end select
        type is (array_string)
            val_len = len(var%txt)
        type is (overflow)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = len(var%loss)
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = len(var%correction)
            end select
        type is (simulation_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = len(var%name)
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = len(var%transformation)
            case(1)
                val_len = len(var%objective_function)
            case(2)
                val_len = len(var%method)
            end select
        type is (watershed)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = len(var%name)
            end select
        type is (toml_error)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = len(var%message)
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_vector_int(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        integer(c_int), intent(in) :: val(val_len)
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (meteo)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%zones)) deallocate(var%zones)
                allocate(var%zones(val_len))
                var%zones = val
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%year_members)) deallocate(var%year_members)
                allocate(var%year_members(val_len))
                var%year_members = val
            case(1)
                if (allocated(var%quantiles)) deallocate(var%quantiles)
                allocate(var%quantiles(val_len))
                var%quantiles = val
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%selected_watersheds)) deallocate(var%selected_watersheds)
                allocate(var%selected_watersheds(val_len))
                var%selected_watersheds = val
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_vector_float(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        real(c_float), intent(in) :: val(val_len)
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (meteo)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%weights)) deallocate(var%weights)
                allocate(var%weights(val_len))
                var%weights = val
            end select
        type is (river)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%obslim)) deallocate(var%obslim)
                allocate(var%obslim(val_len))
                var%obslim = val
            end select
        type is (states)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%h_groundwater)) deallocate(var%h_groundwater)
                allocate(var%h_groundwater(val_len))
                var%h_groundwater = val
            case(1)
                if (allocated(var%q_local)) deallocate(var%q_local)
                allocate(var%q_local(max(2, val_len)))
                if (val_len < 2) then
                    var%q_local = 0.
                    if (val_len == 1) then
                        var%q_local(2) = val(1)
                    endif
                else
                    var%q_local = val
                endif
            case(2)
                if (allocated(var%q_outlet)) deallocate(var%q_outlet)
                allocate(var%q_outlet(max(2, val_len)))
                var%q_outlet = val
                if (val_len < 2) then
                    var%q_outlet = 0.
                    if (val_len == 1) then
                        var%q_outlet(2) = val(1)
                    endif
                else
                    var%q_outlet = val
                endif
            case(3)
                if (allocated(var%h_infl_gw)) deallocate(var%h_infl_gw)
                if (val_len > 0) then
                    allocate(var%h_infl_gw(val_len))
                    var%h_infl_gw = val
                endif
            case(4)
                if (allocated(var%gm_infl_gw)) deallocate(var%gm_infl_gw)
                if (val_len > 0) then
                    allocate(var%gm_infl_gw(val_len))
                    var%gm_infl_gw = val
                endif
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%obslim)) deallocate(var%obslim)
                allocate(var%obslim(val_len))
                var%obslim = val
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_set_vector_derived_type(ptr, ptr_id, val_len, val, val_ptr_id, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        type(c_ptr), intent(in) :: val(val_len)
        integer(c_int), intent(in) :: val_ptr_id
        integer(c_int), intent(in) :: val_id

        integer :: i
        class(*), pointer :: var
        class(*), pointer :: var_val

        call wrapper_allocate_pointer(var, ptr_id)
        call wrapper_allocate_pointer(var_val, val_ptr_id)

        select type(var)
        type is (input_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (input)
                select case(val_id)
                case(0)
                    if (allocated(var%gwinfluence)) deallocate(var%gwinfluence)
                    if (val_len > 0) then
                        allocate(var%gwinfluence(val_len))
                        do i = 1, val_len
                            call c_f_pointer(val(i), var_val)
                            var%gwinfluence(i) = var_val
                        enddo
                    endif
                end select
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (groundwater_reservoir)
                select case(val_id)
                case(0)
                    if (allocated(var%res)) deallocate(var%res)
                    allocate(var%res(val_len))
                    do i = 1, val_len
                        call c_f_pointer(val(i), var_val)
                        var%res(i) = var_val
                    enddo
                end select
            end select
        type is (files)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (array_string)
                select case(val_id)
                case(0)
                    if (allocated(var%groundwaterinfluence)) deallocate(var%groundwaterinfluence)
                    if (val_len > 0) then
                        allocate(var%groundwaterinfluence(val_len))
                        do i = 1, val_len
                            call c_f_pointer(val(i), var_val)
                            var%groundwaterinfluence(i) = var_val
                        enddo
                    endif
                end select
            end select
        type is (influence)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (pumping_reservoir)
                select case(val_id)
                case(0)
                    if (allocated(var%gwi)) deallocate(var%gwi)
                    if (val_len > 0) then
                        allocate(var%gwi(val_len))
                        do i = 1, val_len
                            call c_f_pointer(val(i), var_val)
                            var%gwi(i) = var_val
                        enddo
                    endif
                end select
            end select
        type is (tree)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (watershed)
                select case(val_id)
                case(0)
                    if (allocated(var%watersheds)) deallocate(var%watersheds)
                    allocate(var%watersheds(val_len))
                    do i = 1, val_len
                        call c_f_pointer(val(i), var_val)
                        var%watersheds(i) = var_val
                        var%watersheds(i)%iwatershed = i ! Default value
                        var%watersheds(i)%id_watershed = i ! Default value
                        var%watersheds(i)%id_downstream = 0 ! Default value
                    enddo
                    var%nwatershed = val_len

                    call var%init_river_delay_time() ! Needed by set_max_array_sizes
                    call var%set_max_array_sizes() ! Initialize constants nmax_conc/nmax_prop
                end select
            end select
        type is (input)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                select case(val_id)
                case(0)
                    if (allocated(var%dates)) deallocate(var%dates)
                    allocate(var%dates(val_len))
                    do i = 1, val_len
                        call c_f_pointer(val(i), var_val)
                        call var%dates(i)%init(var_val)
                    enddo
                    var%ntimestep = val_len
                end select
            end select
        type is (states_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (states)
                select case(val_id)
                case(0)
                    if (allocated(var%states)) deallocate(var%states)
                    allocate(var%states(val_len))
                    do i = 1, val_len
                        call c_f_pointer(val(i), var_val)
                        var%states(i) = var_val
                    enddo
                end select
            end select
        type is (forecast_output_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (output)
                select case(val_id)
                case(0)
                    if (allocated(var%riverflow)) deallocate(var%riverflow)
                    allocate(var%riverflow(val_len))
                    do i = 1, val_len
                        call c_f_pointer(val(i), var_val)
                        var%riverflow(i) = var_val
                    enddo
                case(1)
                    if (allocated(var%watertable)) deallocate(var%watertable)
                    allocate(var%watertable(val_len))
                    do i = 1, val_len
                        call c_f_pointer(val(i), var_val)
                        var%watertable(i) = var_val
                    enddo
                end select
            type is (datetime)
                select case(val_id)
                case(0)
                    if (allocated(var%dates)) deallocate(var%dates)
                    allocate(var%dates(val_len))
                    do i = 1, val_len
                        call c_f_pointer(val(i), var_val)
                        var%dates(i) = var_val
                    enddo
                end select
            end select
        end select
        deallocate(var)
        deallocate(var_val)
    end subroutine

    subroutine wrapper_set_array_float(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len(2)
        real(c_float), intent(in) :: val(val_len(1), val_len(2))
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (input)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%data)) deallocate(var%data)
                if (val_len(2) > 0) then
                    allocate(var%data(val_len(1), val_len(2)))
                    var%data = val
                    var%nwatershed = val_len(2)
                    var%ntimestep = val_len(1)
                endif
            end select
        type is (output)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%data)) deallocate(var%data)
                if (val_len(2) > 0) then
                    allocate(var%data(val_len(1), val_len(2)))
                    var%data = val
                    var%nwatershed = val_len(2)
                endif
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_vector_int(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        integer(c_int), intent(out) :: val(val_len)
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (meteo)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%zones)) then
                    val = var%zones
                endif
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%year_members)) then
                    val = var%year_members
                endif
            case(1)
                if (allocated(var%quantiles)) then
                    val = var%quantiles
                endif
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%selected_watersheds)) then
                    val = var%selected_watersheds
                endif
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_vector_float(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        real(c_float), intent(out) :: val(val_len)
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (meteo)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%weights)) then
                    val = var%weights
                endif
            end select
        type is (river)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%obslim)) then
                    val = var%obslim
                endif
            end select
        type is (states)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%h_groundwater)) then
                    val = var%h_groundwater
                endif
            case(1)
                if (allocated(var%q_local)) then
                    val = var%q_local
                endif
            case(2)
                if (allocated(var%q_outlet)) then
                    val = var%q_outlet
                endif
            case(3)
                if (allocated(var%h_infl_gw)) then
                    val = var%h_infl_gw
                endif
            case(4)
                if (allocated(var%gm_infl_gw)) then
                    val = var%gm_infl_gw
                endif
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%obslim)) then
                    val = var%obslim
                endif
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_vector_derived_type(ptr, ptr_id, val_len, val, val_ptr_id, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len
        type(c_ptr), intent(out), target :: val(val_len)
        integer(c_int), intent(in) :: val_ptr_id
        integer(c_int), intent(in) :: val_id

        integer :: i
        class(*), pointer :: var
        class(*), pointer :: var_val

        call wrapper_allocate_pointer(var, ptr_id)
        call wrapper_allocate_pointer(var_val, val_ptr_id)

        select type(var)
        type is (input_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (input)
                select case(val_id)
                case(0)
                    if (allocated(var%gwinfluence)) then
                        do i = 1, val_len
                            var_val => var%gwinfluence(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (files)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (array_string)
                select case(val_id)
                case(0)
                    if (allocated(var%groundwaterinfluence)) then
                        do i = 1, val_len
                            var_val => var%groundwaterinfluence(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (influence)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (pumping_reservoir)
                select case(val_id)
                case(0)
                    if (allocated(var%gwi)) then
                        do i = 1, val_len
                            var_val => var%gwi(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (groundwater_reservoir)
                select case(val_id)
                case(0)
                    if (allocated(var%res)) then
                        do i = 1, val_len
                            var_val => var%res(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (tree)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (watershed)
                select case(val_id)
                case(0)
                    if (allocated(var%watersheds)) then
                        do i = 1, val_len
                            var_val => var%watersheds(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (input)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (datetime)
                select case(val_id)
                case(0)
                    if (allocated(var%dates)) then
                        do i = 1, val_len
                            var_val => var%dates(i)%date
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (states_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (states)
                select case(val_id)
                case(0)
                    if (allocated(var%states)) then
                        do i = 1, val_len
                            var_val => var%states(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (forecast_output_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (output)
                select case(val_id)
                case(0)
                    if (allocated(var%riverflow)) then
                        do i = 1, val_len
                            var_val => var%riverflow(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                case(1)
                    if (allocated(var%watertable)) then
                        do i = 1, val_len
                            var_val => var%watertable(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            type is (datetime)
                select case(val_id)
                case(0)
                    if (allocated(var%dates)) then
                        do i = 1, val_len
                            var_val => var%dates(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        type is (output_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (metrics_riverflow)
                select case(val_id)
                case(0)
                    if (allocated(var%metrics_river)) then
                        do i = 1, val_len
                            var_val => var%metrics_river(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                case(1)
                    if (allocated(var%metrics_opti_river)) then
                        do i = 1, val_len
                            var_val => var%metrics_opti_river(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            type is (metrics_groundwater)
                select case(val_id)
                case(0)
                    if (allocated(var%metrics_gw)) then
                        do i = 1, val_len
                            var_val => var%metrics_gw(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                case(1)
                    if (allocated(var%metrics_opti_gw)) then
                        do i = 1, val_len
                            var_val => var%metrics_opti_gw(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            type is (datetime)
                select case(val_id)
                case(0)
                    if (allocated(var%dates)) then
                        do i = 1, val_len
                            var_val => var%dates(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            type is (output)
                select case(val_id)
                case(0)
                    if (allocated(var%baseflow)) then
                        do i = 1, val_len
                            var_val => var%baseflow(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                case(1)
                    if (allocated(var%drainage)) then
                        do i = 1, val_len
                            var_val => var%drainage(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                case(2)
                    if (allocated(var%exchanges_flow)) then
                        do i = 1, val_len
                            var_val => var%exchanges_flow(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                case(3)
                    if (allocated(var%gw_overflow)) then
                        do i = 1, val_len
                            var_val => var%gw_overflow(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                case(4)
                    if (allocated(var%gw_state)) then
                        do i = 1, val_len
                            var_val => var%gw_state(i)
                            val(i) = c_loc(var_val)
                        enddo
                    end if
                end select
            end select
        end select
        deallocate(var)
        deallocate(var_val)
    end subroutine

    subroutine wrapper_get_vector_size_int(ptr, ptr_id, val_len, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(out) :: val_len
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        val_len = 0
        
        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (meteo)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%zones)) then
                    val_len = size(var%zones)
                endif
            end select
        type is (forecast_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%year_members)) then
                    val_len = size(var%year_members)
                endif
            case(1)
                if (allocated(var%quantiles)) then
                    val_len = size(var%quantiles)
                endif
            end select
        type is (optimization_settings)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%selected_watersheds)) then
                    val_len = size(var%selected_watersheds)
                endif
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_vector_size_float(ptr, ptr_id, val_len, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(out) :: val_len
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        val_len = 0
        
        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (meteo)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%weights)) then
                    val_len = size(var%weights)
                endif
            end select
        type is (river)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = 2
            end select
        type is (states)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%h_groundwater)) then
                    val_len = size(var%h_groundwater)
                endif
            case(1)
                if (allocated(var%q_local)) then
                    val_len = size(var%q_local)
                endif
            case(2)
                if (allocated(var%q_outlet)) then
                    val_len = size(var%q_outlet)
                endif
            case(3)
                if (allocated(var%h_infl_gw)) then
                    val_len = size(var%h_infl_gw)
                endif
            case(4)
                if (allocated(var%gm_infl_gw)) then
                    val_len = size(var%gm_infl_gw)
                endif
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                val_len = 2
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_vector_size_derived_type(ptr, ptr_id, val_len, val_ptr_id, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(out) :: val_len
        integer(c_int), intent(in) :: val_ptr_id
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var
        class(*), pointer :: var_val

        val_len = 0
        
        call wrapper_allocate_pointer(var, ptr_id)
        call wrapper_allocate_pointer(var_val, val_ptr_id)

        select type(var)
        type is (input_collection)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%gwinfluence)) then
                    val_len = size(var%gwinfluence)
                endif
            end select
        type is (influence)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%gwi)) then
                    val_len = size(var%gwi)
                endif
            end select
        type is (files)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%groundwaterinfluence)) then
                    val_len = size(var%groundwaterinfluence)
                endif
            end select
        type is (groundwater)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%res)) then
                    val_len = size(var%res)
                endif
            end select
        type is (tree)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%watersheds)) then
                    val_len = size(var%watersheds)
                endif
            end select
        type is (input)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%dates)) then
                    val_len = size(var%dates)
                endif
            end select
        type is (states_collection)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%states)) then
                    val_len = size(var%states)
                endif
            end select
        type is (forecast_output_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (output)
                select case(val_id)
                case(0)
                    if (allocated(var%riverflow)) then
                        val_len = size(var%riverflow)
                    endif
                case(1)
                    if (allocated(var%watertable)) then
                        val_len = size(var%watertable)
                    endif
                end select
            type is (datetime)
                select case(val_id)
                case(0)
                    if (allocated(var%dates)) then
                        val_len = size(var%dates)
                    endif
                end select
            end select
        type is (output_collection)
            call c_f_pointer(ptr, var)
            select type(var_val)
            type is (metrics_riverflow)
                select case(val_id)
                case(0)
                    if (allocated(var%metrics_river)) then
                        val_len = size(var%metrics_river)
                    endif
                case(1)
                    if (allocated(var%metrics_opti_river)) then
                        val_len = size(var%metrics_opti_river)
                    endif
                end select
            type is (metrics_groundwater)
                select case(val_id)
                case(0)
                    if (allocated(var%metrics_gw)) then
                        val_len = size(var%metrics_gw)
                    endif
                case(1)
                    if (allocated(var%metrics_opti_gw)) then
                        val_len = size(var%metrics_opti_gw)
                    endif
                end select
            type is (datetime)
                select case(val_id)
                case(0)
                    if (allocated(var%dates)) then
                        val_len = size(var%dates)
                    endif
                end select
            type is (output)
                select case(val_id)
                case(0)
                    if (allocated(var%baseflow)) then
                        val_len = size(var%baseflow)
                    endif
                case(1)
                    if (allocated(var%drainage)) then
                        val_len = size(var%drainage)
                    endif
                case(2)
                    if (allocated(var%exchanges_flow)) then
                        val_len = size(var%exchanges_flow)
                    endif
                case(3)
                    if (allocated(var%gw_overflow)) then
                        val_len = size(var%gw_overflow)
                    endif
                case(4)
                    if (allocated(var%gw_state)) then
                        val_len = size(var%gw_state)
                    endif
                end select
            end select
        end select
        deallocate(var)
        deallocate(var_val)
    end subroutine

    subroutine wrapper_get_array_float(ptr, ptr_id, val_len, val, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(in) :: val_len(2)
        real(c_float), intent(out) :: val(val_len(1), val_len(2))
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (input)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%data)) then
                    val = var%data
                endif
            end select
        type is (output)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%data)) then
                    val = var%data
                endif
            end select
        end select
        deallocate(var)
    end subroutine

    subroutine wrapper_get_array_size_float(ptr, ptr_id, val_len, val_id) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ptr_id
        integer(c_int), intent(out) :: val_len(2)
        integer(c_int), intent(in) :: val_id

        class(*), pointer :: var

        val_len = 0
        
        call wrapper_allocate_pointer(var, ptr_id)
        select type(var)
        type is (input)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%data)) then
                    val_len = shape(var%data)
                endif
            end select
        type is (output)
            call c_f_pointer(ptr, var)
            select case(val_id)
            case(0)
                if (allocated(var%data)) then
                    val_len = shape(var%data)
                endif
            end select
        end select
        deallocate(var)
    end subroutine
end module