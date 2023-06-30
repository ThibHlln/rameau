module mod_common_record
    use serde_class, only : serde_record
    use serde_error
    use tomlf
    use datetime_compat
    use datetime_module

    use mod_files
    use mod_optimization
    use mod_input_format
    use mod_output_format
    use mod_forecast

    implicit none
    private

    public :: common_record

    type, extends(serde_record) :: common_record
        character(len=:), allocatable :: name
        type(input_format) :: input_fmt
        type(output_format) :: output_fmt

        type(files) :: filenames
        type(optimization) :: opt
        type(forecast) :: forecast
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
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "name", self%name, "simulation", stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read simulation", origin, "expected string"))
            return
        end if

        call get_value(table, "input-format", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read input-format", origin, "expected table"))
            return
        endif
        call read_input_format(context, error, self%input_fmt, child)
        if (allocated(error)) return

        call get_value(table, "output-format", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read output-format", origin, "expected table"))
            return
        endif
        call read_output_format(context, error, self%output_fmt, child)
        if (allocated(error)) return

        call get_value(table, "forecast", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read forecast", origin, "expected table"))
            return
        endif
        call read_forecast(context, error, self%forecast, child)
        if (allocated(error)) return

        call get_value(table, "optimization", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read optimization", origin, "expected table"))
            return
        endif
        call read_optimization(context, error, self%opt, child)
        if (allocated(error)) return

        call get_value(table, "files", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read files", origin, "expected table"))
            return
        endif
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

        call get_value(table, "days", days, 1, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read days", origin, "expected integer value"))
            return
        end if
        call get_value(table, "hours", hours, 0, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read hours", origin, "expected integer value"))
            return
        end if
        call get_value(table, "minutes", minutes, 0, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read minutes", origin, "expected integer value"))
            return
        end if
        call get_value(table, "seconds", seconds, 0, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read seconds", origin, "expected integer value"))
            return
        end if

        input = timedelta(days, hours, minutes, seconds, 0)
    end subroutine

    subroutine read_forecast(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast), intent(out) :: input
        type(toml_table), intent(inout) :: table

        type(toml_array), pointer :: array

        type(toml_table), pointer :: child
        type(datetime) :: emission_default
        integer :: stat, origin

        emission_default = datetime(huge(stat), 1, 1, 0, 0, 0)

        
        call get_value(table, "forecast", input%forecast, &
            .false., stat, origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read forecast", origin, "expected logical value"))
            return
        end if

        call get_value(table, "emission-date", input%emission_date, &
            emission_default, stat, origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read emission-date", origin, "expected datetime"))
            return
        end if

        call get_value(table, "scope", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read scope", origin, "expected table"))
            return
        endif
        call read_time_step(context, error, input%scope, child)
        if (allocated(error)) return

        call get_value(table, "year-members", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call get_value(table, "year-members", array, stat=stat, origin=origin)
            if (stat /= 0) then
                call fatal_error(error, context%report( &
                    "Cannot read year-members", origin, "expected table or array"))
                return
            endif
            call read_year_members_array(context, input, array)
        else
            call read_year_members_table(context, error, input, child)
            if (allocated(error)) return
        endif

        call get_value(table, "input-format", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read input-format", origin, "expected table"))
            return
        endif
        call read_input_format(context, error, input%input_fmt, child)
        if (allocated(error)) return

        call get_value(table, "files", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read files", origin, "expected table"))
            return
        endif
        if (associated(child)) then
            call read_files(context, error, input%files, child)
            if (allocated(error)) return
        end if

    end subroutine read_forecast

    subroutine read_year_members_array(context, input, array)
        type(toml_context), intent(out) :: context
        type(forecast), intent(inout) :: input
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin

        if (associated(array)) then
            call get_value(array, input%year_members)
        else
            if (allocated(input%year_members)) deallocate(input%year_members)
        endif
    end subroutine read_year_members_array

    subroutine read_year_members_table(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast), intent(inout) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        integer :: first, last, step
        integer :: i, nstep
        real :: real_year

        integer :: def

        def = huge(first)

        call get_value(table, "first", first, def, &
            stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read first", origin, "expected integer value"))
            return
        end if

        call get_value(table, "last", last, def, &
            stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read last", origin, "expected integer value"))
            return
        end if

        call get_value(table, "step", step, 1, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read step", origin, "expected integer value"))
            return
        end if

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
        type(datetime) :: start_default
        integer :: stat, origin

        start_default = datetime(1900, 1, 1, 0, 0, 0)

        call get_value(table, "multiple-meteo-files", input%meteo_files, .false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read multiple-meteo-files", origin, "expected boolean"))
            return
        end if

        call get_value(table, "starting-date", input%starting_date, start_default, &
            stat, origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read starting-date", origin, "expected datetime"))
            return
        end if

        call get_value(table, "time-step", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read time-step", origin, "expected table"))
            return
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

        call get_value(table, "budget", input%budget, .false., &
            stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read budget", origin, "expected boolean"))
            return
        end if
        if (allocated(error)) return

        call get_value(table, "criteria", input%criteria, .true., &
            stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read criteria", origin, "expected boolean"))
            return
        end if
        if (allocated(error)) return

        call get_value(table, "parameters", input%parameters, .true., &
            stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read parameters", origin, "expected boolean"))
            return
        end if
        if (allocated(error)) return
    end subroutine read_output_format

    subroutine read_files(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(files), intent(out) :: input
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        call get_value(table, "rainfall", input%rainfall, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read rainfall", origin, "expected string value"))
            return
        end if

        call get_value(table, "evapotranspiration", input%pet, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read evapotranspiration", origin, "expected string value"))
            return
        end if

        call get_value(table, "snow", input%snow, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read snow", origin, "expected string value"))
            return
        end if

        call get_value(table, "temperature", input%temperature, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read temperature", origin, "expected string value"))
            return
        end if

        call get_value(table, "tree", input%tree, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read tree", origin, "expected string value"))
            return
        end if

        call get_value(table, "river-observation", input%riverobs, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read river-observation", origin, "expected string value"))
            return
        end if

        call get_value(table, "river-pumping", input%riverpumping, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read river-pumping", origin, "expected string value"))
            return
        end if

        call get_value(table, "groundwater-observation", input%groundwaterobs, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read groundwater-observation", origin, "expected string value"))
            return
        end if

        call get_value(table, "groundwater-pumping", input%groundwaterpumping, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read groundwater-pumping", origin, "expected string value"))
            return
        end if

    end subroutine

    subroutine read_optimization(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(optimization), intent(out) :: input
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        integer :: stat, origin

        call get_value(table, "maxit", input%maxit, 0, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read maxit", origin, "expected integer value"))
            return
        end if

        call get_value(table, "starting-cycles", input%cycles, 0, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read starting-cycles", origin, "expected integer value"))
            return
        end if

        call get_value(table, "starting-date", input%starting_date, &
            datetime(huge(stat), 1, 1, 0, 0, 0), stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read starting-date", origin, "expected datetime value"))
            return
        end if

        call get_value(table, "ending-date", input%ending_date, &
            datetime(huge(stat), 1, 1, 0, 0, 0), stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read ending-date", origin, "expected datetime value"))
            return
        end if

        call get_value(table, "transformation", input%transformation, "no", stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read transformation", origin, "expected string value"))
            return
        end if

        call get_value(table, "method", input%selected_basins, "all", stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read method", origin, "expected string value"))
            return
        end if

        call get_value(table, "river-objective-function", input%objective_function, "nse", stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read river-objective-function", origin, "expected string value"))
            return
        end if

        call get_value(table, "output-format", child, stat=stat, origin=origin)
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read output-format", origin, "expected table"))
            return
        endif
        call read_output_format(context, error, input%output_fmt, child)
        if (allocated(error)) return
    end subroutine read_optimization

    subroutine dump_to_toml(self, table)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table

        call set_value(table, "name", self%name)

        call write_files(table, self%filenames)

        call write_input_format(table, self%input_fmt)

        call write_output_format(table, self%output_fmt)

        call write_forecast(table, self%forecast)

        call write_optimization(table, self%opt)
    end subroutine dump_to_toml

    subroutine write_optimization(table, input)
        class(toml_table), intent(inout) :: table
        type(optimization), intent(inout) :: input

        type(toml_table), pointer :: child

        integer :: i, def

        def = huge(i)

        call get_value(table, "optimization", child)

        if (input%maxit > 0) then
            call set_value(child, "maxit", input%maxit)
        endif

        if (input%starting_date%getYear() /= def) then
            call set_value(child, "starting-date", input%starting_date)
        endif

        if (input%ending_date%getYear() /= def) then
            call set_value(child, "ending-date", input%ending_date)
        endif

        if (input%cycles > 0) then
            call set_value(child, "starting-cycles", input%cycles)
        endif

        if (input%transformation /= "no") then
            call set_value(child, "transformation", input%transformation)
        endif

        if (input%selected_basins /= "all") then
            call set_value(child, "method", input%selected_basins)
        endif

        if (input%objective_function /= "nse") then
            call set_value(child, "river-objective-function", &
                input%objective_function)
        endif

        call write_output_format(table, input%output_fmt)
    end subroutine write_optimization

    subroutine write_forecast(table, input)
        type(toml_table), intent(inout) :: table
        type(forecast), intent(in) :: input

        type(datetime) :: emission_default
        type(toml_table), pointer :: child

        integer :: n

        emission_default = datetime(huge(n), 1, 1, 0, 0, 0)

        call get_value(table, "forecast", child)

        if (input%forecast) then
            call set_value(child, "forecast", input%forecast)
        endif

        if (input%emission_date /= emission_default) then
            call set_value(child, "emission-date", input%emission_date)
        endif

        if (input%scope%total_seconds() /= 86400.) then
            call write_time_step(child, input%scope)
        endif

        if (allocated(input%year_members)) then
            call write_year_members(child, input%year_members)
        endif

        call write_input_format(child, input%input_fmt)
        call write_files(child, input%files)
    end subroutine

    subroutine write_input_format(table, input)
        type(toml_table), intent(inout) :: table
        type(input_format), intent(in) :: input

        type(toml_table), pointer :: child
        type(datetime) :: start_default

        start_default = datetime(1900, 1, 1, 0, 0, 0)

        call get_value(table, "input-format", child)

        if (input%meteo_files) then
            call set_value(child, "multiple-meteo-files", input%meteo_files)
        endif

        if (input%starting_date /= start_default) then
            call set_value(child, "starting-date", input%starting_date)
        endif

        if (input%tstep%total_seconds() /= 86400.) then
            call write_time_step(child, input%tstep)
        endif

    end subroutine write_input_format

    subroutine write_output_format(table, input)
        type(toml_table), intent(inout) :: table
        type(output_format), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, "output-format", child)

        if (input%budget) then
            call set_value(child, "budget", input%budget)
        endif

        if (.not. input%criteria) then
            call set_value(child, "criteria", input%criteria)
        endif

        if (.not. input%parameters) then
            call set_value(child, "parameters", input%parameters)
        endif

    end subroutine write_output_format

    subroutine write_files(table, input)
        type(toml_table), intent(inout) :: table
        type(files), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, "files", child)

        if (input%pet /= "") then
            call set_value(child, "evapotranspiration", input%pet)
        endif

        if (input%rainfall /= "") then
            call set_value(child, "rainfall", input%rainfall)
        endif

        if (input%snow /= "") then
            call set_value(child, "snow", input%snow)
        endif

        if (input%temperature /= "") then
            call set_value(child, "temperature", input%temperature)
        endif

        if (input%tree /= "") then
            call set_value(child, "tree", input%tree)
        endif

        if (input%riverobs /= "") then
            call set_value(child, "river-observation", input%riverobs)
        endif

        if (input%riverpumping /= "") then
            call set_value(child, "river-pumping", input%riverpumping)
        endif

        if (input%groundwaterobs /= "") then
            call set_value(child, "groundwater-observation", input%groundwaterobs)
        endif

        if (input%groundwaterpumping /= "") then
            call set_value(child, "groundwater-pumping", input%groundwaterpumping)
        endif
    end subroutine

    subroutine write_time_step(table, input)
        type(toml_table), intent(inout) :: table
        type(timedelta), intent(in) :: input

        type(toml_table), pointer :: child

        call get_value(table, "time-step", child)
        child%inline = .true.

        if (input%getDays() > 0) then
            call set_value(child, "days", input%getDays())
        endif
        if (input%getHours() > 0) then
            call set_value(child, "hours", input%getHours())
        endif
        if (input%getMinutes() > 0) then
            call set_value(child, "minutes", input%getMinutes())
        endif
        if (input%getSeconds() > 0) then
            call set_value(child, "seconds", input%getSeconds())
        endif

    end subroutine write_time_step

    subroutine write_year_members(table, input)
        type(toml_table), intent(inout) :: table
        integer, intent(in) :: input(:)

        type(toml_array), pointer :: array

        call get_value(table, "year_members", array)
        call set_value(array, input)

    end subroutine write_year_members

end module mod_common_record