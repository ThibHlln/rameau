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
module wrapper_sub_ftopy
    use iso_c_binding

    use datetime_module
    use tomlf_error, only : toml_error

    use mod_main
    use mod_tree, only: tree
    use mod_transfer_reservoir, only: transfer_reservoir
    use mod_thornthwaite_reservoir, only: thornthwaite_reservoir
    use mod_states_collection, only: states_collection
    use mod_snow_reservoir, only: snow_reservoir
    use mod_edijatno_reservoir, only: edijatno_reservoir
    use mod_pumping_reservoir, only: pumping_reservoir
    use mod_groundwater_reservoir, only: groundwater_reservoir
    use mod_input_collection, only: input_collection
    use mod_simulation, only: simulation
    use mod_opti_simulation, only: opti_simulation
    use mod_forecast_simulation, only: forecast_simulation
    use mod_output_collection, only: output_collection
    use mod_forecast_output_collection, only: forecast_output_collection
    use mod_forecast_settings, only: forecast_settings
    use mod_optimization_settings, only: optimization_settings
    use mod_simulation_settings, only: simulation_settings
    use mod_output_settings, only: output_settings
    use mod_model, only: model
    use mod_files, only: files

    use mod_toml_utils
    use mod_io, only: create_directory

    use mod_utils_strings

    use wrapper_ftopy, only: ptr_sim

    implicit none
  
    public

contains

    ! Main
    subroutine main_run_main(file_toml) bind(c)
        character(kind=c_char), intent(in) :: file_toml(1024 + 1)

        character(len=1024) :: file_toml1
        type(toml_error), allocatable, target :: error

        call copy_string_ctof(file_toml, file_toml1)
        if (trim(file_toml1) /= "") then
            select case (trim(file_toml1))
                case ('-h', '--help')
                    call print_help()
                    return
            end select
        else
            call print_help()
            return
        end if
        call run_main(file_toml1, error)
        if (allocated(error)) print*, error%message
    end subroutine

    ! Datetime
    subroutine datetime_get_datetime( &
        ptr, year, month, day, hour, minute, second, millisecond) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(out) :: year, month, day, hour, minute, second, millisecond

        type(datetime), pointer :: date

        call c_f_pointer(ptr, date)

        year = date%getYear()
        month = date%getMonth()
        day = date%getDay()
        hour = date%getHour()
        minute = date%getMinute()
        second = date%getSecond()
        millisecond = date%getMillisecond()
    end subroutine

    subroutine datetime_set_datetime( &
        ptr, year, month, day, hour, minute, second, millisecond) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in), optional :: year, month, day, hour, minute, second, millisecond

        type(datetime), pointer :: date
        integer :: tyear = 1
        integer :: tmonth = 1
        integer :: tday = 1
        integer :: thour = 0
        integer :: tminute = 0
        integer :: tsecond = 0
        integer :: tmillisecond = 0

        call c_f_pointer(ptr, date)

        if (present(year)) tyear = year
        if (present(month)) tmonth = month
        if (present(day)) tday = day
        if (present(hour)) thour = hour
        if (present(minute)) tminute = minute
        if (present(second)) tsecond = second
        if (present(millisecond)) tmillisecond = millisecond

        date = datetime(year=tyear, month=tmonth, day=tday, &
            minute=tminute, second=tsecond, &
            millisecond=tmillisecond)
    end subroutine

    ! Tree
    subroutine tree_set_connection(ptr, d, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        integer(c_int), intent(in) :: val(d(1), d(2))

        type(tree), pointer :: var
        integer :: i

        call c_f_pointer(ptr, var)

        do i = 1, d(2)
            var%watersheds(i)%iwatershed = val(1, i)
            var%watersheds(i)%id_watershed = val(2, i)
            var%watersheds(i)%id_downstream = val(3, i)
        enddo

        call var%set_strahler_order()
        call var%set_default_meteo() ! Depends on iwatershed
    end subroutine

    subroutine tree_get_connection(ptr, d, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: d(2)
        integer(c_int), intent(out) :: val(d(1), d(2))

        type(tree), pointer :: var
        integer :: i

        call c_f_pointer(ptr, var)

        do i = 1, d(2)
            val(1, i) = var%watersheds(i)%iwatershed
            val(2, i) = var%watersheds(i)%id_watershed
            val(3, i) = var%watersheds(i)%id_downstream
        enddo
    end subroutine

    subroutine tree_get_steps_to_update_size(ptr, ibas, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ibas
        integer(c_int), intent(out) :: d(2)

        integer :: n
        type(tree), pointer :: var

        call c_f_pointer(ptr, var)

        call var%get_step_to_update_size(ibas, n)
        d(1) = n
        d(2) = 5
    end subroutine

    subroutine tree_get_steps_to_update(ptr, ibas, d, val) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: ibas
        integer(c_int), intent(in) :: d(2)
        real(c_float), intent(out) :: val(d(1), d(2))

        type(tree), pointer :: var
        real :: val2(d(1), d(2))

        call c_f_pointer(ptr, var)

        call var%get_step_to_update(ibas, d(1), val2)
        val = val2
    end subroutine

    ! Transfert reservoir
    subroutine transfer_reservoir_transfer(ptr, total_runoff, deltat, runoff, seepage, overfl) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: total_runoff
        integer(c_int), intent(in) :: deltat
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: seepage
        real(c_float), intent(out) :: overfl

        type(transfer_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        call var%halflife%init(deltat, .false.)
        call var%overflow%halflife%init(deltat, .true.)
        call var%transf(total_runoff, runoff, seepage, overfl)
    end subroutine

    ! Thornthwaite reservoir
    subroutine thornthwaite_reservoir_production(ptr, rain, pet, runoff, aet, upet) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: rain
        real(c_float), intent(in) :: pet
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: aet
        real(c_float), intent(out) :: upet

        type(thornthwaite_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        call var%production(rain, pet, runoff, aet, upet)
    end subroutine

    ! States collection
    subroutine states_collection_from_file(ptr, path, len1) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: path(len1 + 1)

        type(states_collection), pointer :: var
        character(len=len1) :: var1

        call c_f_pointer(ptr, var)
        call copy_string_ctof(path, var1)
        call var%from_file(var1, var%error)
    end subroutine

    subroutine states_collection_to_file(ptr, path, len1, ids, d) bind(c)
        type(c_ptr), intent(in) :: ptr
        integer(c_int), intent(in) :: len1
        character(kind=c_char), intent(in) :: path(len1 + 1)
        integer(c_int), intent(in) :: d
        integer(c_int), intent(in) :: ids(d)

        type(states_collection), pointer :: var
        character(len=len1) :: var1

        call c_f_pointer(ptr, var)
        call copy_string_ctof(path, var1)
        call var%to_file(var1, ids)
    end subroutine

    subroutine states_collection_get_error(ptr, ptr1) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(out) :: ptr1

        type(states_collection), pointer :: var
        type(toml_error), pointer :: var1

        call c_f_pointer(ptr, var)
        if (.not. allocated(var%error)) then
            allocate(var%error)
            var%error%stat = 0.0
        endif
        var1 => var%error
        ptr1 = c_loc(var1)
    end subroutine

    ! Snow reservoir
    subroutine snow_reservoir_production(ptr, rain, pet, snow, temp, deltat, &
        soilmelt, snowmelt, runoff, aet, upet) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: rain
        real(c_float), intent(in) :: pet
        real(c_float), intent(in) :: snow
        real(c_float), intent(in) :: temp
        integer(c_int), intent(in) :: deltat
        real(c_float), intent(out) :: soilmelt
        real(c_float), intent(out) :: snowmelt
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: aet
        real(c_float), intent(out) :: upet

        type(snow_reservoir), pointer :: var
        call c_f_pointer(ptr, var)

        ! Mandatory to initialize parameters either if
        ! they were not already initialized or if they changed.
        call var%init(deltat)
        call var%production(rain, pet, snow, temp, soilmelt, snowmelt, &
            runoff, aet, upet)
    end subroutine

    ! Progressive reservoir
    subroutine edijatno_reservoir_production(ptr, rain, pet, runoff, aet, upet) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: rain
        real(c_float), intent(in) :: pet
        real(c_float), intent(out) :: runoff
        real(c_float), intent(out) :: aet
        real(c_float), intent(out) :: upet

        type(edijatno_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        call var%production(rain, pet, runoff, aet, upet)
    end subroutine

    ! Pumping reservoir
    subroutine pumping_reservoir_budget(ptr, flow_in, flow_out) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: flow_in
        real(c_float), intent(out) :: flow_out

        type(pumping_reservoir), pointer :: var
        call c_f_pointer(ptr, var)
        call var%pumping_budget(flow_in, flow_out)
    end subroutine

    ! Groundwater reservoir
    subroutine groundwater_reservoir_transfer(ptr, seepage, deltat, &
            baseflow, drainage, gw_overflow, exchanges, unmet_pump) bind(c)
        type(c_ptr), intent(in) :: ptr
        real(c_float), intent(in) :: seepage
        integer(c_int), intent(in) :: deltat
        real(c_float), intent(out) :: baseflow
        real(c_float), intent(out) :: drainage
        real(c_float), intent(out) :: gw_overflow
        real(c_float), intent(out) :: exchanges
        real(c_float), intent(out) :: unmet_pump

        type(groundwater_reservoir), pointer :: var
        real :: flow
        real :: h

        call c_f_pointer(ptr, var)
        call var%halflife%init(deltat, .false.)
        call var%overflow%halflife%init(deltat, .false.)
        call var%drain(seepage, flow, gw_overflow, h, unmet_pump)
        call var%get_baseflow(flow, baseflow)
        call var%get_drainage(flow, drainage)
        call var%ext_drain(baseflow, exchanges)
    end subroutine

    ! Input collection
    subroutine input_collection_read_data_from_files(ptr) bind(c)
        type(c_ptr), intent(in) :: ptr

        type(input_collection), pointer :: val

        call c_f_pointer(ptr, val)

        call val%allocate_all_meteo_inputs()

        call val%read_meteo_from_files(val%filenames, val%error)
        if (allocated(val%error)) return
        call val%read_observation_from_files(val%filenames, val%error)
        if (allocated(val%error)) return
    end subroutine

    ! Simulation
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

    ! Model
    subroutine model_create_simulation(ptr, ptr1, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1
        type(c_ptr), intent(in) :: ptr2

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim
        type(simulation_settings), pointer :: opt

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call c_f_pointer(ptr2, opt)
        select type(p => sim%ptr)
        class is (simulation)
            call var%create_simulation(p, var%error, sim_opt=opt)
        end select
    end subroutine

    subroutine model_run_simulation(ptr, ptr1, ptr2) bind(c)
        type(c_ptr), intent(in) :: ptr
        type(c_ptr), intent(in) :: ptr1
        type(c_ptr), intent(in) :: ptr2

        type(model), pointer :: var
        type(ptr_sim), pointer :: sim
        type(simulation_settings), pointer :: opt

        call c_f_pointer(ptr, var)
        call c_f_pointer(ptr1, sim)
        call c_f_pointer(ptr2, opt)
        select type(p => sim%ptr)
        class is (simulation)
            call var%run_simulation(p, var%error, sim_opt=opt)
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
            watershed_tree, &
            var%error &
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
end module