module mod_common_record
    use kind_parameter, only : i4
    use serde_class, only : serde_record
    use serde_error
    use tomlf
    use datetime_compat
    use datetime_module

    use mod_files
    use mod_input_format
    use mod_output_format
    use mod_optimization_options
    use mod_forecast_options
    use mod_spinup_options
    use mod_my_date

    use mod_keywords

    implicit none

    integer(i4), private :: ii4
    integer(i8), private :: ii

    type, extends(serde_record) :: common_record
        character(len=:), allocatable :: name
        type(my_date) :: starting_date
        type(input_format) :: input_fmt
        type(output_format) :: output_fmt
        type(files) :: filenames
        type(optimization_options) :: opt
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
        type(datetime) :: date

        call get_value(table, yname, self%name, "simulation", stat=stat, origin=origin)
        call error_message(yname, 'string value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, date, &
            datetime(huge(ii4), 1, 1), stat=stat, origin=origin)
        call error_message(yemission, 'datetime value', stat, origin, context, error)
        if (allocated(error)) return

        if (date%getYear() /= huge(ii4)) then
            call self%starting_date%init(date)
        endif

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

    subroutine read_time_step(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(timedelta), intent(out) :: pinput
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

        pinput = timedelta(days, hours, minutes, seconds, 0)
    end subroutine

    subroutine read_forecast(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast_options), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        type(toml_array), pointer :: array

        type(toml_table), pointer :: child
        integer :: stat, origin
        type(datetime) :: date
        type(timedelta) :: delta

        call get_value(table, yforecast, pinput%forecast, &
            .false., stat, origin)
        call error_message(yforecast, 'logical value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, yemission, date, datetime(huge(ii4), 1, 1), stat=stat, origin=origin)
        call error_message(yemission, 'datetime value', stat, origin, context, error)
        if (allocated(error)) return
        if (date%getYear() /= huge(ii4)) then
            call pinput%emission_date%init(date)
        endif

        call get_value(table, ypumping_date, date, datetime(huge(ii4), 1, 1), stat=stat, origin=origin)
        call error_message(ypumping_date, 'datetime value', stat, origin, context, error)
        if (allocated(error)) return
        if (date%getYear() /= huge(ii4)) then
            call pinput%pumping_date%init(date)
        endif

        call get_value(table, yscope, child, stat=stat, origin=origin)
        call error_message(yscope, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call read_time_step(context, error, delta, child)
        call pinput%scope%init(delta)
        if (allocated(error)) return

        call get_value(table, ymembers, child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call get_value(table, ymembers, array, stat=stat, origin=origin)
            call error_message(ymembers, 'table or array', &
                stat, origin, context, error)
            if (allocated(error)) return
            call read_year_members_array(context, pinput, array, error)
            if (allocated(error)) return
        else
            call read_year_members_table(context, error, pinput, child)
            if (allocated(error)) return
        endif

        call get_value(table, ycorrection, pinput%correction, &
            "no", stat=stat, origin=origin)
        call error_message(yforecast, 'string value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, yquantiles_output, pinput%quantiles_output, &
            .false., stat=stat, origin=origin)
        call error_message(yquantiles_output, 'logical value', stat, origin, context, error)
        if (allocated(error)) return

        call get_value(table, yquantiles, array, &
            requested=.false., stat=stat, origin=origin)
        call error_message(yquantiles, 'array', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (associated(array)) then
            call read_quantiles_array(context, pinput%quantiles, array, error)
        endif
        if (allocated(error)) return

        call get_value(table, ynorain, pinput%norain, &
            .false., stat, origin)
        call error_message(ynorain, 'logical value', stat, origin, context, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_quantiles_array(context, pinput, array, error)
        type(toml_context), intent(out) :: context
        integer, allocatable, intent(out) :: pinput(:)
        type(toml_array), pointer, intent(inout) :: array
        type(error_type), allocatable, intent(out) :: error

        integer :: stat, origin

        call get_value(array, pinput, stat=stat, origin=origin)
        call error_message(yquantiles, 'integer value', stat, origin, context, error)
        if (allocated(error)) return

        if (size(pinput) == 0) then
            call fatal_error(error, context%report( &
                "Array ", origin, " size should be at least 1."))
            return
        endif
    end subroutine

    subroutine read_year_members_array(context, pinput, array, error)
        type(toml_context), intent(out) :: context
        type(forecast_options), intent(inout) :: pinput
        type(toml_array), pointer, intent(inout) :: array
        type(error_type), allocatable, intent(out) :: error

        integer :: stat, origin

        if (associated(array)) then
            call get_value(array, pinput%year_members, stat=stat, origin=origin)
            call error_message(ymembers, 'real value', stat, origin, context, error)
            if (allocated(error)) return
        else
            if (allocated(pinput%year_members)) deallocate(pinput%year_members)
        endif
    end subroutine

    subroutine read_selected_basins_array(context, pinput, array, error)
        type(toml_context), intent(out) :: context
        integer, allocatable, intent(out) :: pinput(:)
        type(toml_array), pointer, intent(inout) :: array
        type(error_type), allocatable, intent(out) :: error

        integer :: stat, origin

        call get_value(array, pinput, stat=stat, origin=origin)
        call error_message(yselected_basins, 'integer value', stat, origin, context, error)
        if (allocated(error)) return

        if (size(pinput) == 0) then
            call fatal_error(error, context%report( &
                "Array ", origin, " size should be at least 1."))
            return
        endif
    end subroutine

    subroutine read_year_members_table(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast_options), intent(inout) :: pinput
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
            allocate(pinput%year_members(nstep))
            do i = 1, nstep
                pinput%year_members(i) = first + step * (i - 1)
            enddo
        endif
    end subroutine

    subroutine read_input_format(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(input_format), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        integer :: stat, origin
        type(timedelta) :: delta
        type(datetime) :: date

        call get_value(table, ymeteo_files, pinput%meteo_files, .false., &
            stat=stat, origin=origin)
        call error_message(ymeteo_files, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, date, datetime(1900, 1, 1), stat=stat, origin=origin)
        call error_message(ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        if (date%getYear() /= huge(ii4)) then
            call pinput%starting_date%init(date)
        endif

        call get_value(table, ytstep, child, stat=stat, origin=origin)
        call error_message(ytstep, 'table', stat, origin, &
            context, error)
        if (allocated(error)) return

        call read_time_step(context, error, delta, child)
        call pinput%tstep%init(delta)
        if (allocated(error)) return
    end subroutine

    subroutine read_output_format(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(output_format), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, ybudget, pinput%budget, .false., &
            stat=stat, origin=origin)
        call error_message(ybudget, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ycriteria, pinput%criteria, .true., &
            stat=stat, origin=origin)
        call error_message(ybudget, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yparameters, pinput%parameters, .true., &
            stat=stat, origin=origin)
        call error_message(yparameters, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytoml, pinput%toml, .true., &
            stat=stat, origin=origin)
        call error_message(ytoml, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystates, pinput%states, .true., &
            stat=stat, origin=origin)
        call error_message(ystates, 'boolean value', stat, origin, &
            context, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_files(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(files), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, yrainfall, pinput%rainfall, stat=stat, &
            origin=origin)
        call error_message(yrainfall, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ypet, pinput%pet, stat=stat, origin=origin)
        call error_message(ypet, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ysnow, pinput%snow, stat=stat, origin=origin)
        call error_message(ysnow, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytemperature, pinput%temperature, &
            stat=stat, origin=origin)
        call error_message(ytemperature, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ytree, pinput%tree, &
            stat=stat, origin=origin)
        call error_message(ytree, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yriverobs, pinput%riverobs, &
            stat=stat, origin=origin)
        call error_message(yriverobs, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yriverpumping, pinput%riverpumping, &
            stat=stat, origin=origin)
        call error_message(yriverpumping, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ygwobs, pinput%groundwaterobs, &
            stat=stat, origin=origin)
        call error_message(ygwobs, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ygwpumping, pinput%groundwaterpumping, &
            stat=stat, origin=origin)
        call error_message(ygwpumping, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystates, pinput%states, &
            stat=stat, origin=origin)
        call error_message(ystates, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_spinup(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(spinup_options), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        type(datetime) :: date
        integer :: stat, origin

        call get_value(table, ycycles, pinput%cycles, 0, stat=stat, origin=origin)
        call error_message(ycycles, 'integer value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, date, datetime(huge(ii4), 1, 1), &
            stat=stat, origin=origin)
        call error_message(ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        if (date%getYear() /= huge(ii4)) then
            call pinput%starting_date%init(date)
        endif

        call get_value(table, yending_date, date, datetime(huge(ii4), 1, 1), &
            stat=stat, origin=origin)
        call error_message(yending_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        if (date%getYear() /= huge(ii4)) then
            call pinput%ending_date%init(date)
        endif
    end subroutine

    subroutine read_optimization(context, error, pinput, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(optimization_options), intent(out) :: pinput
        type(toml_table), intent(inout) :: table

        character(len=1024) :: fmt
        integer :: stat, origin
        type(datetime) :: date
        type(toml_array), pointer :: array

        call get_value(table, ymaxit, pinput%maxit, 0, stat=stat, origin=origin)
        call error_message(ymaxit, 'integer value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ystarting_date, date, datetime(huge(ii4), 1, 1), &
            stat=stat, origin=origin)
        call error_message(ystarting_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        if (date%getYear() /= huge(ii4)) then
            call pinput%starting_date%init(date)
        endif

        call get_value(table, yending_date, date, datetime(huge(ii4), 1, 1), &
            stat=stat, origin=origin)
        call error_message(yending_date, 'datetime value', stat, origin, &
            context, error)
        if (allocated(error)) return
        if (date%getYear() /= huge(ii4)) then
            call pinput%ending_date%init(date)
        endif

        call get_value(table, ytransformation, pinput%transformation, &
            "no", stat=stat, origin=origin)
        call error_message(ytransformation, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, ymethod, pinput%method, &
            "all", stat=stat, origin=origin)
        call error_message(ymethod, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        call get_value(table, yobjective_function, pinput%objective_function, &
            "nse", stat=stat, origin=origin)
        call error_message(yobjective_function, 'string value', stat, origin, &
            context, error)
        if (allocated(error)) return

        if ((pinput%objective_function /= 'nse') .and. &
            (pinput%objective_function /= 'kge') .and. &
            (pinput%objective_function /= 'kge_2012')) then
            write(fmt, *)"Objective function ", &
                pinput%objective_function," is not available."
            call fatal_error(error, trim(fmt))
            return
        endif

        call get_value(table, yselected_basins, array, &
            requested=.false., stat=stat, origin=origin)
        call error_message(yselected_basins, 'array', &
            stat, origin, context, error)
        if (allocated(error)) return

        if (associated(array)) then
            call read_selected_basins_array(context, pinput%selected_basins, array, error)
        endif
        if (allocated(error)) return

    end subroutine

    subroutine dump_to_toml(self, table)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table

        call set_value(table, yname, trim(self%name))

        if (self%starting_date%date_sec /= huge(ii)) then
            call set_value(table, ystarting_date, self%starting_date%date)
        endif

        call write_files(table, self%filenames)

        call write_input_format(table, self%input_fmt)

        call write_output_format(table, self%output_fmt)

        call write_spinup(table, self%spinup)

        call write_forecast(table, self%forecast)

        call write_optimization(table, self%opt)
    end subroutine

    subroutine write_spinup(table, pinput)
        class(toml_table), intent(inout) :: table
        type(spinup_options), intent(inout) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, yspinup, child)

        if (pinput%starting_date%date_sec /= huge(ii)) then
            call set_value(child, ystarting_date, pinput%starting_date%date)
        endif

        if (pinput%ending_date%date_sec /= huge(ii)) then
            call set_value(child, yending_date, pinput%ending_date%date)
        endif

        call set_value(child, ycycles, pinput%cycles)
    end subroutine

    subroutine write_optimization(table, pinput)
        class(toml_table), intent(inout) :: table
        type(optimization_options), intent(inout) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, yoptimization, child)

        call set_value(child, ymaxit, pinput%maxit)

        if (pinput%starting_date%date_sec /= huge(ii)) then
            call set_value(child, ystarting_date, pinput%starting_date%date)
        endif

        if (pinput%ending_date%date_sec /= huge(ii)) then
            call set_value(child, yending_date, pinput%ending_date%date)
        endif

        call set_value(child, ytransformation, pinput%transformation)
        call set_value(child, ymethod, pinput%method)
        call set_value(child, yobjective_function, &
            pinput%objective_function)

        if (allocated(pinput%selected_basins)) then
            call write_selected_basins(child, pinput%selected_basins)
        endif
    end subroutine

    subroutine write_forecast(table, pinput)
        type(toml_table), intent(inout) :: table
        type(forecast_options), intent(in) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, yforecast, child)

        call set_value(child, yforecast, pinput%forecast)

        if (pinput%emission_date%date_sec /= huge(ii)) then
            call set_value(child, yemission, pinput%emission_date%date)
        endif

        if (pinput%pumping_date%date_sec /= huge(ii)) then
            call set_value(child, ypumping_date, pinput%pumping_date%date)
        endif

        if (pinput%scope%delta_sec /= 86400) then
            call write_time_step(child, pinput%scope%delta, yscope)
        endif

        if (allocated(pinput%year_members)) then
           call write_year_members(child, pinput%year_members)
        endif

        call set_value(child, ycorrection, pinput%correction)
        call set_value(child, yquantiles_output, pinput%quantiles_output)
        call write_quantiles(child, pinput%quantiles)
        call set_value(child, ynorain, pinput%norain)
    end subroutine

    subroutine write_input_format(table, pinput)
        type(toml_table), intent(inout) :: table
        type(input_format), intent(in) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, yinput_format, child)

        call set_value(child, ymeteo_files, pinput%meteo_files)

        if (pinput%starting_date%date_sec /= huge(ii)) then
            call set_value(child, ystarting_date, pinput%starting_date%date)
        endif

        if (pinput%tstep%delta_sec /= 86400.) then
            call write_time_step(child, pinput%tstep%delta, ystep)
        endif
    end subroutine

    subroutine write_output_format(table, pinput)
        type(toml_table), intent(inout) :: table
        type(output_format), intent(in) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, youtput_format, child)

        call set_value(child, ybudget, pinput%budget)
        call set_value(child, ycriteria, pinput%criteria)
        call set_value(child, yparameters, pinput%parameters)
        call set_value(child, ytoml, pinput%toml)
        call set_value(child, ystates, pinput%states)
    end subroutine

    subroutine write_files(table, pinput)
        type(toml_table), intent(inout) :: table
        type(files), intent(in) :: pinput

        type(toml_table), pointer :: child

        call get_value(table, yfiles, child)

        call set_value(child, ypet, pinput%pet)
        call set_value(child, yrainfall, pinput%rainfall)
        call set_value(child, ysnow, pinput%snow)
        call set_value(child, ytemperature, pinput%temperature)
        call set_value(child, ytree, pinput%tree)
        call set_value(child, yriverobs, pinput%riverobs)
        call set_value(child, yriverpumping, pinput%riverpumping)
        call set_value(child, ygwobs, pinput%groundwaterobs)
        call set_value(child, ygwpumping, pinput%groundwaterpumping)
        call set_value(child, ystates, pinput%states)
    end subroutine

    subroutine write_time_step(table, pinput, ylabel)
        type(toml_table), intent(inout) :: table
        type(timedelta), intent(in) :: pinput
        character(len=*), intent(in) :: ylabel

        type(toml_table), pointer :: child

        if (pinput%total_seconds() > 0) then
            call get_value(table, ylabel, child)
            child%inline = .true.

            if (pinput%getDays() > 0) then
                call set_value(child, ydays, pinput%getDays())
            endif
            if (pinput%getHours() > 0) then
                call set_value(child, yhours, pinput%getHours())
            endif
            if (pinput%getMinutes() > 0) then
                call set_value(child, yminutes, pinput%getMinutes())
            endif
            if (pinput%getSeconds() > 0) then
                call set_value(child, yseconds, pinput%getSeconds())
            endif
        endif

    end subroutine

    subroutine write_year_members(table, pinput)
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: pinput(:)

        type(toml_array), pointer :: array

        call get_value(table, ymembers, array)
        call set_value(array, pinput)
    end subroutine

    subroutine write_quantiles(table, pinput)
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: pinput(:)

        type(toml_array), pointer :: array

        call get_value(table, yquantiles, array)
        call set_value(array, pinput)
    end subroutine

    subroutine write_selected_basins(table, pinput)
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: pinput(:)

        type(toml_array), pointer :: array

        call get_value(table, yselected_basins, array)
        call set_value(array, pinput)
    end subroutine

end module mod_common_record