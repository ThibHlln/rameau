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
module mod_common_record
    use stdlib_kinds, only : i8 => int64
    use serde_class, only : serde_record
    use tomlf_error, only : toml_error, make_error
    use tomlf
    use datetime_compat
    use datetime_module
    use stdlib_sorting

    use mod_files
    use mod_input_format
    use mod_output_settings
    use mod_optimization_settings
    use mod_forecast_settings
    use mod_spinup_settings
    use mod_my_date

    use mod_keywords, only : error_message

    implicit none

    integer(i8), private :: ii

    type, extends(serde_record) :: common_record
        character(len=:), allocatable :: name
        type(my_date) :: starting_date
        type(input_format) :: input_fmt
        type(output_settings) :: output_opts
        type(files) :: filenames
        type(optimization_settings) :: opt
        type(forecast_settings) :: forecast
        type(spinup_settings) :: spinup
    contains
        !> Read configuration data from TOML data structure
        procedure :: load_from_toml
        !> Write configuration data to TOML data structure
        procedure :: dump_to_toml
        procedure, private :: read_time_step
        procedure, private :: read_forecast
        procedure, private :: read_quantiles_array
        procedure, private :: read_year_members_array
        procedure, private :: read_selected_watersheds_array
        procedure, private :: read_year_members_table
        procedure, private :: read_input_format
        procedure, private :: read_output_settings
        procedure, private :: read_files
        procedure, private :: read_spinup
        procedure, private :: read_optimization
        procedure, private :: write_spinup
        procedure, private :: write_optimization
        procedure, private :: write_forecast
        procedure, private :: write_input_format
        procedure, private :: write_output_settings
        procedure, private :: write_files
        procedure, private :: write_time_step
        procedure, private :: write_year_members
        procedure, private :: write_quantiles
        procedure, private :: write_selected_watersheds
    end type common_record

contains

    subroutine load_from_toml(self, table, context, error)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(toml_error), allocatable, intent(out) :: error
        type(toml_context), intent(out) :: context

        type(toml_table), pointer :: child

        integer :: stat, origin
        type(datetime) :: date

        call get_value(table, self%kw%yname, self%name, "simulation", &
            stat=stat, origin=origin)
        call error_message(self%kw%yname, 'string value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ystarting_date, date, &
            datetime(9999, 12, 31), stat=stat, origin=origin)
        call error_message(self%kw%ystarting_date, 'datetime value', &
            stat, origin, context, error)
        if (allocated(error)) return
        call self%starting_date%init(date)

        call get_value(table, self%kw%yinput_format, child, &
            stat=stat, origin=origin)
        call error_message(self%kw%yinput_format, &
            'table', stat, origin, context, error)
        if (allocated(error)) return

        call self%read_input_format(context, error, self%input_fmt, child)
        if (allocated(error)) return

        call get_value(table, self%kw%youtput_settings, child, &
            stat=stat, origin=origin)
        call error_message(self%kw%youtput_settings, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        call self%read_output_settings(context, error, self%output_opts, child)
        if (allocated(error)) return

        call get_value(table, self%kw%yspinup, child, &
            stat=stat, origin=origin)
        call error_message(self%kw%yspinup, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        call self%read_spinup(context, error, self%spinup, child)
        if (allocated(error)) return

        call get_value(table, self%kw%yforecast, child, &
            stat=stat, origin=origin)
        call error_message(self%kw%yforecast, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        call self%read_forecast(context, error, self%forecast, child)
        if (allocated(error)) return

        call get_value(table, self%kw%yoptimization, child, &
            stat=stat, origin=origin)
        call error_message(self%kw%yoptimization, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        call self%read_optimization(context, error, self%opt, child)
        if (allocated(error)) return

        call get_value(table, self%kw%yfiles, child, &
            requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yfiles, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_files(context, error, self%filenames, child)
            if (allocated(error)) return
        end if
    end subroutine load_from_toml

    subroutine read_time_step(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(timedelta), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        integer :: stat, origin
        integer :: days, hours, minutes, seconds

        call get_value(table, self%kw%ydays, days, 0, &
            stat=stat, origin=origin)
        call error_message(self%kw%ydays, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yhours, hours, 0, &
            stat=stat, origin=origin)
        call error_message(self%kw%yhours, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yminutes, minutes, 0, &
            stat=stat, origin=origin)
        call error_message(self%kw%yminutes, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yseconds, seconds, 0, &
            stat=stat, origin=origin)
        call error_message(self%kw%yseconds, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        pinput = timedelta(days, hours, minutes, seconds, 0)
    end subroutine

    subroutine read_forecast(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(forecast_settings), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        type(toml_array), pointer :: array

        type(toml_table), pointer :: child
        integer :: stat, origin
        type(datetime) :: date
        type(timedelta) :: delta

        call get_value(table, self%kw%yforecast, pinput%forecast, &
            .false., stat, origin)
        call error_message(self%kw%yforecast, 'logical value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yemission, date, &
            datetime(9999, 12, 31), stat=stat, origin=origin)
        call error_message(self%kw%yemission, 'datetime value', &
            stat, origin, context, error)
        if (allocated(error)) return
        call pinput%emission_date%init(date)

        call get_value(table, self%kw%ypumping_date, date, &
            datetime(9999, 12, 31), stat=stat, origin=origin)
        call error_message(self%kw%ypumping_date, 'datetime value', &
            stat, origin, context, error)
        if (allocated(error)) return
        call pinput%pumping_date%init(date)

        call get_value(table, self%kw%yscope, child, &
            stat=stat, origin=origin)
        call error_message(self%kw%yscope, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        call self%read_time_step(context, error, delta, child)
        if (delta%total_seconds() == 0) then
            delta = timedelta(1, 0, 0, 0, 0)
        endif
        call pinput%scope%init(delta)
        if (allocated(error)) return

        call get_value(table, self%kw%ymembers, child,&
            stat=stat, origin=origin)
        if (.not. associated(child)) then
            call get_value(table, self%kw%ymembers, array, &
                stat=stat, origin=origin)
            call error_message(self%kw%ymembers, 'table or array', &
                stat, origin, context, error)
            if (allocated(error)) return
            call self%read_year_members_array(context, pinput, array, error)
            if (allocated(error)) return
        else
            call self%read_year_members_table(context, error, pinput, child)
            if (allocated(error)) return
        endif

        call get_value(table, self%kw%ycorrection, pinput%correction, &
            "no", stat=stat, origin=origin)
        call error_message(self%kw%ycorrection, 'string value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yquantiles_output, &
            pinput%quantiles_output, .false., stat=stat, origin=origin)
        call error_message(self%kw%yquantiles_output, 'logical value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yquantiles, array, &
            requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yquantiles, 'array', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (associated(array)) then
            call self%read_quantiles_array(context, pinput%quantiles, array, error)
        endif
        if (allocated(error)) return

        call get_value(table, self%kw%ynorain, pinput%norain, &
            .false., stat, origin)
        call error_message(self%kw%ynorain, 'logical value', &
            stat, origin, context, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_quantiles_array(self, context, pinput, array, error)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        integer, allocatable, intent(out) :: pinput(:)
        type(toml_array), pointer, intent(inout) :: array
        type(toml_error), allocatable, intent(out) :: error

        integer :: stat, origin

        call get_value(array, pinput, stat=stat, origin=origin)
        call error_message(self%kw%yquantiles, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (size(pinput) == 0) then
            call make_error(error, context%report( &
                "Array ", origin, " size should be at least 1."))
            return
        endif
    end subroutine

    subroutine read_year_members_array(self, context, pinput, array, error)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(forecast_settings), intent(inout) :: pinput
        type(toml_array), pointer, intent(inout) :: array
        type(toml_error), allocatable, intent(out) :: error

        integer :: stat, origin

        if (associated(array)) then
            call get_value(array, pinput%year_members, &
                stat=stat, origin=origin)
            call error_message(self%kw%ymembers, 'real value', &
                stat, origin, context, error)
            if (allocated(error)) return
        else
            if (allocated(pinput%year_members)) deallocate(pinput%year_members)
        endif
    end subroutine

    subroutine read_selected_watersheds_array(self, context, pinput, array, error)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        integer, allocatable, intent(out) :: pinput(:)
        type(toml_array), pointer, intent(inout) :: array
        type(toml_error), allocatable, intent(out) :: error

        integer :: stat, origin

        call get_value(array, pinput, stat=stat, origin=origin)
        call error_message(self%kw%yselected_watersheds, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (size(pinput) == 0) then
            call make_error(error, context%report( &
                "Array ", origin, " size should be at least 1."))
            return
        endif
    end subroutine

    subroutine read_year_members_table(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(forecast_settings), intent(inout) :: pinput
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        integer :: first, last, step
        integer :: i, nstep
        real :: real_year

        integer :: def

        def = 9999

        call get_value(table, self%kw%yfirst, first, def, &
            stat=stat, origin=origin)
        call error_message(self%kw%yfirst, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ylast, last, def, &
            stat=stat, origin=origin)
        call error_message(self%kw%ylast, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ystep, step, 1, &
            stat=stat, origin=origin)
        call error_message(self%kw%ystep, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        if ((first /= def) .and. (last /= def) .and. (last > first)) then
            real_year = (last-first) / step
            nstep = ceiling(real_year)
            allocate(pinput%year_members(nstep))
            do i = 1, nstep
                pinput%year_members(i) = first + step * (i - 1)
            enddo
        endif
    end subroutine

    subroutine read_input_format(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(input_format), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        integer :: stat, origin
        type(timedelta) :: delta
        type(datetime) :: date

        call get_value(table, self%kw%ymeteo_files, pinput%meteo_files, .false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ymeteo_files, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ystarting_date, date, &
            datetime(9999, 12, 31), stat=stat, origin=origin)
        call error_message(self%kw%ystarting_date, 'datetime value', &
            stat, origin, context, error)
        if (allocated(error)) return
        call pinput%starting_date%init(date)

        call get_value(table, self%kw%ytstep, child, stat=stat, origin=origin)
        call error_message(self%kw%ytstep, 'table', stat, origin, &
            context, error)
        if (allocated(error)) return

        call self%read_time_step(context, error, delta, child)
        if (delta%total_seconds() > 0.0) then
            call pinput%tstep%init(delta)
        endif
        if (allocated(error)) return
    end subroutine

    subroutine read_output_settings(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(output_settings), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, self%kw%ybudget, pinput%budget, .false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ybudget, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ymetrics, pinput%metrics, .true., &
            stat=stat, origin=origin)
        call error_message(self%kw%ymetrics, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yparameters, pinput%parameters, .true., &
            stat=stat, origin=origin)
        call error_message(self%kw%yparameters, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ytoml, pinput%toml, .true., &
            stat=stat, origin=origin)
        call error_message(self%kw%ytoml, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ystates, pinput%states, .true., &
            stat=stat, origin=origin)
        call error_message(self%kw%ystates, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_files(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(files), intent(out) :: pinput
        type(toml_table), intent(inout) :: table
        
        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%yrainfall, pinput%rainfall, '', stat=stat, &
            origin=origin)
        call error_message(self%kw%yrainfall, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ypet, pinput%pet, '', stat=stat, origin=origin)
        call error_message(self%kw%ypet, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ysnow, pinput%snow, '', stat=stat, origin=origin)
        call error_message(self%kw%ysnow, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ytemperature, pinput%temperature, '', &
            stat=stat, origin=origin)
        call error_message(self%kw%ytemperature, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ytree, pinput%tree, '', &
            stat=stat, origin=origin)
        call error_message(self%kw%ytree, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yriverobs, pinput%riverobs, '', &
            stat=stat, origin=origin)
        call error_message(self%kw%yriverobs, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yriverpumping, pinput%riverpumping, '', &
            stat=stat, origin=origin)
        call error_message(self%kw%yriverpumping, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ygwobs, pinput%groundwaterobs, '', &
            stat=stat, origin=origin)
        call error_message(self%kw%ygwobs, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ygwpumping, pinput%groundwaterpumping, '', &
            stat=stat, origin=origin)
        call error_message(self%kw%ygwpumping, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ystates, pinput%states, '', &
            stat=stat, origin=origin)
        call error_message(self%kw%ystates, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ygwinfluence, child, requested=.false.,  &
            stat=stat, origin=origin)
        call error_message(self%kw%ygwinfluence, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_files_influence(context, error, pinput, child)
            if (allocated(error)) return
        endif
    end subroutine

    subroutine read_files_influence(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(files), intent(inout) :: input
        type(toml_table), intent(inout) :: table

        type(toml_key), allocatable :: list(:)
        integer :: stat, origin
        integer :: i
        integer :: m, n
        integer, allocatable :: nums(:)
        character(len=1000) :: str

        m = 0
        n = 0

        call table%get_keys(list)

        ! Get the size of groundwaterinfluence
        do i = 1, size(list)
            read(list(i)%key, *, iostat=stat) m
            if (stat == 0) then
                n = n + 1
            endif
        enddo

        ! If size of influence greather than 0
        if (n > 0) then
            allocate(input%groundwaterinfluence(n))
            allocate(nums(n))
            n=0
            ! Get the integer values
            do i = 1, size(list)
                read(list(i)%key, *, iostat=stat) m
                if (stat == 0) then
                    n = n + 1
                    nums(n) = m
                endif
            enddo

            ! Order the integer values
            call ord_sort(nums)
            do i = 1, size(nums)
                ! Sould be sequence of order 1 starting from 1
                if (i /= nums(i)) then
                    call make_error(error, &
                        "Error in the numeration of groundwaterinfluence file names")
                    return
                endif
                write(str, '(I0)') nums(i)
                call get_value(table, trim(str), &
                    input%groundwaterinfluence(i)%txt, '', &
                    stat=stat, origin=origin)
                call error_message(trim(str), &
                    'string value', stat, origin, context, error)
                if (allocated(error)) return
            enddo
        endif
    end subroutine

    subroutine read_spinup(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(spinup_settings), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        type(datetime) :: date
        integer :: stat, origin

        call get_value(table, self%kw%ycycles, pinput%cycles, 0, stat=stat, origin=origin)
        call error_message(self%kw%ycycles, 'integer value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ystarting_date, date, datetime(9999, 12, 31), &
            stat=stat, origin=origin)
        call error_message(self%kw%ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        call pinput%starting_date%init(date)

        call get_value(table, self%kw%yending_date, date, datetime(9999, 12, 31), &
            stat=stat, origin=origin)
        call error_message(self%kw%yending_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        call pinput%ending_date%init(date)
    end subroutine

    subroutine read_optimization(self, context, error, pinput, table)
        class(common_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(optimization_settings), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        character(len=1024) :: fmt
        integer :: stat, origin
        type(datetime) :: date
        type(toml_array), pointer :: array

        call get_value(table, self%kw%ymaxit, pinput%maxit, 0, stat=stat, origin=origin)
        call error_message(self%kw%ymaxit, 'integer value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ystarting_date, date, datetime(9999, 12, 31), &
            stat=stat, origin=origin)
        call error_message(self%kw%ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        call pinput%starting_date%init(date)

        call get_value(table, self%kw%yending_date, date, datetime(9999, 12, 31), &
            stat=stat, origin=origin)
        call error_message(self%kw%yending_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        call pinput%ending_date%init(date)

        call get_value(table, self%kw%ytransformation, pinput%transformation, &
            "no", stat=stat, origin=origin)
        call error_message(self%kw%ytransformation, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%ymethod, pinput%method, &
            "all", stat=stat, origin=origin)
        call error_message(self%kw%ymethod, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, self%kw%yobjective_function, pinput%objective_function, &
            "nse", stat=stat, origin=origin)
        call error_message(self%kw%yobjective_function, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        if ((pinput%objective_function /= 'nse') .and. &
            (pinput%objective_function /= 'kge') .and. &
            (pinput%objective_function /= 'kge_2012')) then
            write(fmt, *)"Objective function ", &
                pinput%objective_function," is not available."
            call make_error(error, trim(fmt))
            return
        endif

        call get_value(table, self%kw%yselected_watersheds, array, &
            requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yselected_watersheds, 'array', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (associated(array)) then
            call self%read_selected_watersheds_array(context, pinput%selected_watersheds, array, error)
        endif
        if (allocated(error)) return

        call get_value(table, self%kw%yverbose, pinput%verbose, &
            .false., stat=stat, origin=origin)
        call error_message(self%kw%yverbose, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

    end subroutine

    subroutine dump_to_toml(self, table, error)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(toml_error), allocatable, intent(out) :: error

        call set_value(table, self%kw%yname, trim(self%name))

        if (self%starting_date%date_sec /= huge(ii)) then
            call set_value(table, self%kw%ystarting_date, self%starting_date%date)
        endif

        call self%write_files(table, self%filenames)

        call self%write_input_format(table, self%input_fmt)

        call self%write_output_settings(table, self%output_opts)

        call self%write_spinup(table, self%spinup)

        call self%write_forecast(table, self%forecast)

        call self%write_optimization(table, self%opt)
    end subroutine

    subroutine write_spinup(self, table, pinput)
        class(common_record), intent(inout) :: self
        class(toml_table), intent(inout) :: table
        type(spinup_settings), intent(inout) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, self%kw%yspinup, child)

        if (pinput%starting_date%date_sec /= huge(ii)) then
            call set_value(child, self%kw%ystarting_date, pinput%starting_date%date)
        endif

        if (pinput%ending_date%date_sec /= huge(ii)) then
            call set_value(child, self%kw%yending_date, pinput%ending_date%date)
        endif

        call set_value(child, self%kw%ycycles, pinput%cycles)
    end subroutine

    subroutine write_optimization(self, table, pinput)
        class(common_record), intent(inout) :: self
        class(toml_table), intent(inout) :: table
        type(optimization_settings), intent(inout) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, self%kw%yoptimization, child)

        call set_value(child, self%kw%ymaxit, pinput%maxit)

        if (pinput%starting_date%date_sec /= huge(ii)) then
            call set_value(child, self%kw%ystarting_date, pinput%starting_date%date)
        endif

        if (pinput%ending_date%date_sec /= huge(ii)) then
            call set_value(child, self%kw%yending_date, pinput%ending_date%date)
        endif

        call set_value(child, self%kw%ytransformation, pinput%transformation)
        call set_value(child, self%kw%ymethod, pinput%method)
        call set_value(child, self%kw%yobjective_function, &
            pinput%objective_function)

        if (allocated(pinput%selected_watersheds)) then
            if (size(pinput%selected_watersheds) > 0) then
                call self%write_selected_watersheds(child, pinput%selected_watersheds)
            endif
        endif

        call set_value(child, self%kw%yverbose, pinput%verbose)
    end subroutine

    subroutine write_forecast(self, table, pinput)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(forecast_settings), intent(in) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, self%kw%yforecast, child)

        call set_value(child, self%kw%yforecast, pinput%forecast)

        if (pinput%emission_date%date_sec /= huge(ii)) then
            call set_value(child, self%kw%yemission, pinput%emission_date%date)
        endif

        if (pinput%pumping_date%date_sec /= huge(ii)) then
            call set_value(child, self%kw%ypumping_date, pinput%pumping_date%date)
        endif

        call self%write_time_step(child, pinput%scope%delta, self%kw%yscope)

        if (allocated(pinput%year_members)) then
            call self%write_year_members(child, pinput%year_members)
        endif

        call set_value(child, self%kw%ycorrection, pinput%correction)
        call set_value(child, self%kw%yquantiles_output, pinput%quantiles_output)
        call self%write_quantiles(child, pinput%quantiles)
        call set_value(child, self%kw%ynorain, pinput%norain)
    end subroutine

    subroutine write_input_format(self, table, pinput)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(input_format), intent(in) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, self%kw%yinput_format, child)

        call set_value(child, self%kw%ymeteo_files, pinput%meteo_files)

        if (pinput%starting_date%date_sec /= huge(ii)) then
            call set_value(child, self%kw%ystarting_date, pinput%starting_date%date)
        endif

        call self%write_time_step(child, pinput%tstep%delta, self%kw%ytstep)
    end subroutine

    subroutine write_output_settings(self, table, pinput)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(output_settings), intent(in) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, self%kw%youtput_settings, child)

        call set_value(child, self%kw%ybudget, pinput%budget)
        call set_value(child, self%kw%ymetrics, pinput%metrics)
        call set_value(child, self%kw%yparameters, pinput%parameters)
        call set_value(child, self%kw%ytoml, pinput%toml)
        call set_value(child, self%kw%ystates, pinput%states)
    end subroutine

    subroutine write_files(self, table, pinput)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(files), intent(in) :: pinput

        type(toml_table), pointer :: child, child2
        character(len=1000) :: tmp
        integer :: i

        call get_value(table, self%kw%yfiles, child)

        call set_value(child, self%kw%ypet, pinput%pet)
        call set_value(child, self%kw%yrainfall, pinput%rainfall)
        call set_value(child, self%kw%ysnow, pinput%snow)
        call set_value(child, self%kw%ytemperature, pinput%temperature)
        call set_value(child, self%kw%ytree, pinput%tree)
        call set_value(child, self%kw%yriverobs, pinput%riverobs)
        call set_value(child, self%kw%yriverpumping, pinput%riverpumping)
        call set_value(child, self%kw%ygwobs, pinput%groundwaterobs)
        call set_value(child, self%kw%ygwpumping, pinput%groundwaterpumping)

        if (allocated(pinput%groundwaterinfluence)) then
            if (size(pinput%groundwaterinfluence) > 0) then
                do i = 1, size(pinput%groundwaterinfluence)
                    call get_value(child, self%kw%ygwinfluence, child2)
                    child2%implicit = .true.
                    child2%dotidx = 1
                    write(tmp, "(I0)") i
                    call set_value(child2, trim(tmp), &
                        pinput%groundwaterinfluence(i)%txt)
                enddo
            endif
        endif

        call set_value(child, self%kw%ystates, pinput%states)
    end subroutine

    subroutine write_time_step(self, table, pinput, ylabel)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(timedelta), intent(in) :: pinput
        character(len=*), intent(in) :: ylabel

        type(toml_table), pointer :: child

        call get_value(table, ylabel, child)
        child%inline = .true.

        if (pinput%total_seconds() > 0) then
            if (pinput%getDays() > 0) then
                call set_value(child, self%kw%ydays, pinput%getDays())
            endif
            if (pinput%getHours() > 0) then
                call set_value(child, self%kw%yhours, pinput%getHours())
            endif
            if (pinput%getMinutes() > 0) then
                call set_value(child, self%kw%yminutes, pinput%getMinutes())
            endif
            if (pinput%getSeconds() > 0) then
                call set_value(child, self%kw%yseconds, pinput%getSeconds())
            endif
        else
            call set_value(child, self%kw%yseconds, pinput%getSeconds())
        endif

    end subroutine

    subroutine write_year_members(self, table, pinput)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: pinput(:)

        type(toml_array), pointer :: array

        call get_value(table, self%kw%ymembers, array)
        call set_value(array, pinput)
    end subroutine

    subroutine write_quantiles(self, table, pinput)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: pinput(:)

        type(toml_array), pointer :: array

        call get_value(table, self%kw%yquantiles, array)
        call set_value(array, pinput)
    end subroutine

    subroutine write_selected_watersheds(self, table, pinput)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: pinput(:)

        type(toml_array), pointer :: array

        call get_value(table, self%kw%yselected_watersheds, array)
        call set_value(array, pinput)
    end subroutine

end module mod_common_record