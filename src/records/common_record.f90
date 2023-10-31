module mod_common_record
    use serde_class, only : serde_record
    use serde_error
    use tomlf
    use datetime_compat
    use datetime_module

    use mod_files
    use mod_input_format
    use mod_output_format
    use mod_optimization
    use mod_forecast_options
    use mod_spinup_options

    use mod_keywords

    implicit none

    private

    type(datetime) :: datetime_default

    public :: common_record

    type, extends(serde_record) :: common_record
        character(len=:), allocatable :: name
        type(datetime) :: starting_date
        type(input_format) :: input_fmt
        type(output_format) :: output_fmt
        type(files) :: filenames
        type(optimization) :: opt
        type(forecast_options) :: forecast
        type(spinup_options) :: spinup
    contains
        !> Read configuration data from TOML data structure
        procedure :: load_from_toml
        !> Write configuration data to TOML data structure
        procedure :: dump_to_toml
    end type common_record

contains

    subroutine load_from_toml(self, table, context, error)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(error_type), allocatable, intent(out) :: error
        type(toml_context), intent(out) :: context

        type(toml_table), pointer :: child

        integer :: stat, origin

        datetime_default = datetime(1900, 1, 1, 0, 0, 0)

        call get_value(table, yname, self%name, "simulation", stat=stat, origin=origin)
        call error_message(yname, 'string value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, self%starting_date, &
            datetime_default, stat, origin)
        call error_message(yemission, 'datetime value', stat, origin, context, error)

        call get_value(table, yinput_format, child, stat=stat, origin=origin)
        call error_message(yinput_format, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call read_input_format(context, error, self%input_fmt, child)
        if (allocated(error)) return

        call get_value(table, youtput_format, child, stat=stat, origin=origin)
        call error_message(youtput_format, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call read_output_format(context, error, self%output_fmt, child)
        if (allocated(error)) return

        call get_value(table, yspinup, child, stat=stat, origin=origin)
        call error_message(yspinup, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call read_spinup(context, error, self%spinup, child)
        if (allocated(error)) return

        call get_value(table, yforecast, child, stat=stat, origin=origin)
        call error_message(yforecast, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call read_forecast(context, error, self%forecast, child)
        if (allocated(error)) return

        call get_value(table, yoptimization, child, stat=stat, origin=origin)
        call error_message(yoptimization, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call read_optimization(context, error, self%opt, child)
        if (allocated(error)) return

        call get_value(table, yfiles, child, requested=.false., stat=stat, origin=origin)
        call error_message(yfiles, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_files(context, error, self%filenames, child)
            if (allocated(error)) return
        end if
    end subroutine load_from_toml

    subroutine read_time_step(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(timedelta), intent(out) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin
        integer :: days, hours, minutes, seconds

        call get_value(table, ydays, days, 1, stat=stat, origin=origin)
        call error_message(ydays, 'integer value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, yhours, hours, 0, stat=stat, origin=origin)
        call error_message(yhours, 'integer value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, yminutes, minutes, 0, stat=stat, origin=origin)
        call error_message(yminutes, 'integer value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, yseconds, seconds, 0, stat=stat, origin=origin)
        call error_message(yseconds, 'integer value', stat, origin, context, error)
        if (allocated(error)) return

        input = timedelta(days, hours, minutes, seconds, 0)
    end subroutine

    subroutine read_forecast(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast_options), intent(out) :: input
        type(toml_table), intent(inout) :: table

        type(toml_array), pointer :: array

        type(toml_table), pointer :: child
        integer :: stat, origin


        call get_value(table, yforecast, input%forecast, &
            .false., stat, origin)
        call error_message(yforecast, 'logical value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, yemission, input%emission_date, &
            datetime_default, stat, origin)
        call error_message(yemission, 'datetime value', stat, origin, context, error)

        call get_value(table, ypumping_date, input%pumping_date, &
            datetime_default, stat, origin)
        call error_message(ypumping_date, 'datetime value', stat, origin, context, error)

        call get_value(table, yscope, child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call error_message(yscope, 'table', 1, origin, context, error)
            if (allocated(error)) return
        endif
        call read_time_step(context, error, input%scope, child)
        if (allocated(error)) return

        call get_value(table, ymembers, child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call get_value(table, ymembers, array, stat=stat, origin=origin)
            call error_message(ymembers, 'table or array', &
                stat, origin, context, error)
            if (allocated(error)) return
            call read_year_members_array(context, input, array)
        else
            call read_year_members_table(context, error, input, child)
            if (allocated(error)) return
        endif

        call get_value(table, yinput_format, child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call error_message(yinput_format, 'table', 1, origin, context, error)
            if (allocated(error)) return
        endif
        call read_input_format(context, error, input%inputc%fmt, child)
        if (allocated(error)) return

        call get_value(table, yfiles, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yfiles, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_files(context, error, input%inputc%filenames, child)
            if (allocated(error)) return
        end if

        call get_value(table, ycorrection, input%correction, &
            "no", stat, origin)
        call error_message(yforecast, 'string value', stat, origin, context, error)
        if (allocated(error)) return

    end subroutine read_forecast

    subroutine read_year_members_array(context, input, array)
        type(toml_context), intent(out) :: context
        type(forecast_options), intent(inout) :: input
        type(toml_array), pointer, intent(inout) :: array

        if (associated(array)) then
            call get_value(array, input%year_members)
        else
            if (allocated(input%year_members)) deallocate(input%year_members)
        endif
    end subroutine read_year_members_array

    subroutine read_year_members_table(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast_options), intent(inout) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        integer :: first, last, step
        integer :: i, nstep
        real :: real_year

        integer :: def

        def = 1900

        call get_value(table, yfirst, first, def, &
            stat=stat, origin=origin)
        call error_message(yfirst, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, ylast, last, def, &
            stat=stat, origin=origin)
        call error_message(ylast, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, ystep, step, 1, &
            stat=stat, origin=origin)
        call error_message(ystep, 'integer value', &
            stat, origin, context, error)
        if (allocated(error)) return

        if ((first /= def) .and. (last /= def) .and. (last > first)) then
            real_year = (last-first) / step
            nstep = ceiling(real_year)
            allocate(input%year_members(nstep))
            do i = 1, nstep
                input%year_members(i) = first + step * (i - 1)
            enddo
        endif
    end subroutine read_year_members_table

    subroutine read_input_format(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(input_format), intent(out) :: input
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        integer :: stat, origin

        call get_value(table, ymeteo_files, input%meteo_files, .false., &
            stat=stat, origin=origin)
        call error_message(ymeteo_files, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, input%starting_date, &
            datetime_default, stat, origin)
        call error_message(ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytstep, child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call error_message(ytstep, 'table', 1, origin, &
                context, error)
            if (allocated(error)) return
        endif
        call read_time_step(context, error, input%tstep, child)
        if (allocated(error)) return

    end subroutine read_input_format

    subroutine read_output_format(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(output_format), intent(out) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, ybudget, input%budget, .false., &
            stat=stat, origin=origin)
        call error_message(ybudget, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ycriteria, input%criteria, .true., &
            stat=stat, origin=origin)
        call error_message(ybudget, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yparameters, input%parameters, .true., &
            stat=stat, origin=origin)
        call error_message(yparameters, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytoml, input%toml, .true., &
            stat=stat, origin=origin)
        call error_message(ytoml, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystates, input%states, .true., &
            stat=stat, origin=origin)
        call error_message(ystates, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return
    end subroutine read_output_format

    subroutine read_files(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(files), intent(out) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, yrainfall, input%rainfall, stat=stat, &
            origin=origin)
        call error_message(yrainfall, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ypet, input%pet, stat=stat, origin=origin)
        call error_message(ypet, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ysnow, input%snow, stat=stat, origin=origin)
        call error_message(ysnow, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytemperature, input%temperature, &
            stat=stat, origin=origin)
        call error_message(ytemperature, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytree, input%tree, &
            stat=stat, origin=origin)
        call error_message(ytree, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yriverobs, input%riverobs, &
            stat=stat, origin=origin)
        call error_message(yriverobs, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yriverpumping, input%riverpumping, &
            stat=stat, origin=origin)
        call error_message(yriverpumping, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ygwobs, input%groundwaterobs, &
            stat=stat, origin=origin)
        call error_message(ygwobs, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ygwpumping, input%groundwaterpumping, &
            stat=stat, origin=origin)
        call error_message(ygwpumping, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystates, input%states, &
            stat=stat, origin=origin)
        call error_message(ystates, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_spinup(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(spinup_options), intent(out) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, ycycles, input%cycles, 1, stat=stat, origin=origin)
        call error_message(ycycles, 'integer value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, input%starting_date, &
            datetime_default, stat=stat, origin=origin)
        call error_message(ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yending_date, input%ending_date, &
            datetime_default, stat=stat, origin=origin)
        call error_message(yending_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return

    end subroutine

    subroutine read_optimization(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(optimization), intent(out) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, ymaxit, input%maxit, 0, stat=stat, origin=origin)
        call error_message(ymaxit, 'integer value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, input%starting_date, &
            datetime_default, stat=stat, origin=origin)
        call error_message(ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yending_date, input%ending_date, &
            datetime_default, stat=stat, origin=origin)
        call error_message(yending_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytransformation, input%transformation, &
            "no", stat=stat, origin=origin)
        call error_message(ytransformation, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yselected_basins, input%selected_basins, &
            "all", stat=stat, origin=origin)
        call error_message(yselected_basins, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yobjective_function, input%objective_function, &
            "nse", stat=stat, origin=origin)
        call error_message(yobjective_function, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return
    end subroutine

    subroutine dump_to_toml(self, table)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table

        datetime_default = datetime(1900, 1, 1, 0, 0, 0)

        call set_value(table, yname, trim(self%name))

        if (self%starting_date /= datetime_default) then
            call set_value(table, ystarting_date, self%starting_date)
        endif

        call write_files(table, self%filenames)

        call write_input_format(table, self%input_fmt)

        call write_output_format(table, self%output_fmt)

        call write_spinup(table, self%spinup)

        call write_forecast(table, self%forecast)

        call write_optimization(table, self%opt)
    end subroutine

    subroutine write_spinup(table, input)
        class(toml_table), intent(inout) :: table
        type(spinup_options), intent(inout) :: input

        type(toml_table), pointer :: child

        call get_value(table, yspinup, child)

        if (input%starting_date /= datetime_default) then
            call set_value(child, ystarting_date, input%starting_date)
        endif

        if (input%ending_date /= datetime_default) then
            call set_value(child, yending_date, input%ending_date)
        endif

        call set_value(child, ycycles, input%cycles)
    end subroutine

    subroutine write_optimization(table, input)
        class(toml_table), intent(inout) :: table
        type(optimization), intent(inout) :: input

        type(toml_table), pointer :: child

        call get_value(table, yoptimization, child)

        call set_value(child, ymaxit, input%maxit)

        if (input%starting_date /= datetime_default) then
            call set_value(child, ystarting_date, input%starting_date)
        endif

        if (input%ending_date /= datetime_default) then
            call set_value(child, yending_date, input%ending_date)
        endif

        call set_value(child, ytransformation, input%transformation)
        call set_value(child, yselected_basins, input%selected_basins)
        call set_value(child, yobjective_function, &
            input%objective_function)
    end subroutine write_optimization

    subroutine write_forecast(table, input)
        type(toml_table), intent(inout) :: table
        type(forecast_options), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, yforecast, child)

        call set_value(child, yforecast, input%forecast)

        if (input%emission_date /= datetime_default) then
            call set_value(child, yemission, input%emission_date)
        endif

        if (input%pumping_date /= datetime_default) then
            call set_value(child, ypumping_date, input%pumping_date)
        endif

        if (input%scope%total_seconds() /= 86400.) then
            call write_time_step(child, input%scope)
        endif

        if (allocated(input%year_members)) then
           call write_year_members(child, input%year_members)
        endif

        call write_input_format(child, input%inputc%fmt)
        call write_files_forecast(child, input%inputc%filenames)

        call set_value(child, ycorrection, input%correction)
    end subroutine

    subroutine write_input_format(table, input)
        type(toml_table), intent(inout) :: table
        type(input_format), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, yinput_format, child)

        call set_value(child, ymeteo_files, input%meteo_files)

        if (input%starting_date /= datetime_default) then
            call set_value(child, ystarting_date, input%starting_date)
        endif

        if (input%tstep%total_seconds() /= 86400.) then
            call write_time_step(child, input%tstep)
        endif

    end subroutine write_input_format

    subroutine write_output_format(table, input)
        type(toml_table), intent(inout) :: table
        type(output_format), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, youtput_format, child)

        call set_value(child, ybudget, input%budget)
        call set_value(child, ycriteria, input%criteria)
        call set_value(child, yparameters, input%parameters)
        call set_value(child, ytoml, input%toml)
        call set_value(child, ystates, input%states)
    end subroutine write_output_format

    subroutine write_files_forecast(table, input)
        type(toml_table), intent(inout) :: table
        type(files), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, yfiles, child)

        call set_value(child, ypet, input%pet)
        call set_value(child, yrainfall, input%rainfall)
        call set_value(child, ysnow, input%snow)
        call set_value(child, ytemperature, input%temperature)
    end subroutine

    subroutine write_files(table, input)
        type(toml_table), intent(inout) :: table
        type(files), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, yfiles, child)

        call set_value(child, ypet, input%pet)
        call set_value(child, yrainfall, input%rainfall)
        call set_value(child, ysnow, input%snow)
        call set_value(child, ytemperature, input%temperature)
        call set_value(child, ytree, input%tree)
        call set_value(child, yriverobs, input%riverobs)
        call set_value(child, yriverpumping, input%riverpumping)
        call set_value(child, ygwobs, input%groundwaterobs)
        call set_value(child, ygwpumping, input%groundwaterpumping)
        call set_value(child, ystates, input%states)
    end subroutine

    subroutine write_time_step(table, input)
        type(toml_table), intent(inout) :: table
        type(timedelta), intent(in) :: input

        type(toml_table), pointer :: child

        if (input%total_seconds() > 0) then
            call get_value(table, ytstep, child)
            child%inline = .true.

            if (input%getDays() > 0) then
                call set_value(child, ydays, input%getDays())
            endif
            if (input%getHours() > 0) then
                call set_value(child, yhours, input%getHours())
            endif
            if (input%getMinutes() > 0) then
                call set_value(child, yminutes, input%getMinutes())
            endif
            if (input%getSeconds() > 0) then
                call set_value(child, yseconds, input%getSeconds())
            endif
        endif

    end subroutine write_time_step

    subroutine write_year_members(table, input)
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: input(:)

        type(toml_array), pointer :: array

        call get_value(table, ymembers, array)
        call set_value(array, input)

    end subroutine write_year_members

end module mod_common_record