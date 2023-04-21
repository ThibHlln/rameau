module mod_common_record
    use iso_fortran_env, only : stderr => error_unit
    use serde_class, only : serde_record
    use serde_error
    use tomlf
    use datetime_compat
    use datetime_module

    use mod_files
    use mod_optimization

    implicit none
    private

    public :: common_record

    type, extends(serde_record) :: common_record
        character(len=:), allocatable :: name
        logical :: meteo_files
        type(datetime) :: starting_date
        type(timedelta) :: tstep

        type(files) :: filenames
        type(optimization) :: opt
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
        type(datetime) :: start_default

        integer :: stat, origin

        start_default = datetime(1900, 1, 1, 0, 0, 0)

        call get_value(table, "name", self%name, "simulation", stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read simulation", origin, "expected string"))
            return
        end if

        call get_value(table, "multiple-meteo-files", self%meteo_files, .false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read multiple-meteo-files", origin, "expected boolean"))
            return
        end if

        call get_value(table, "starting-date", self%starting_date, start_default, &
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
        call read_time_step(context, error, self%tstep, child)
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
    end subroutine read_optimization

    subroutine dump_to_toml(self, table)
        class(common_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table

        integer :: stat
        type(datetime) :: start_default
        type(toml_table), pointer :: child

        start_default = datetime(1900, 1, 1, 0, 0, 0)

        call set_value(table, "name", self%name)
        if (self%meteo_files) then
            call set_value(table, "multiple-meteo-files", self%meteo_files)
        endif

        if (self%starting_date /= start_default) then
            call set_value(table, "starting-date", self%starting_date)
        endif

        if (self%tstep%total_seconds() /= 86400.) then
            call write_time_step(table, self%tstep)
        endif

        call get_value(table, "optimization", child)

        if (self%opt%maxit > 0) then
            call set_value(child, "maxit", self%opt%maxit)
        endif

        if (self%opt%starting_date%getYear() /= huge(stat)) then
            call set_value(child, "starting-date", self%opt%starting_date)
        endif

        if (self%opt%ending_date%getYear() /= huge(stat)) then
            call set_value(child, "ending-date", self%opt%ending_date)
        endif

        if (self%opt%cycles > 0) then
            call set_value(child, "starting-cycles", self%opt%cycles)
        endif

        if (self%opt%transformation /= "no") then
            call set_value(child, "transformation", self%opt%transformation)
        endif

        if (self%opt%selected_basins /= "all") then
            call set_value(child, "method", self%opt%selected_basins)
        endif

        if (self%opt%objective_function /= "nse") then
            call set_value(child, "river-objective-function", self%opt%objective_function)
        endif

        call get_value(table, "files", child)

        call set_value(child, "evapotranspiration", self%filenames%pet)

        call set_value(child, "rainfall", self%filenames%rainfall)

        if (self%filenames%snow /= "") then
            call set_value(child, "snow", self%filenames%snow)
        endif

        if (self%filenames%temperature /= "") then
            call set_value(child, "temperature", self%filenames%temperature)
        endif

        call set_value(child, "tree", self%filenames%tree)

        if (self%filenames%riverobs /= "") then
            call set_value(child, "river-observation", self%filenames%riverobs)
        endif

        if (self%filenames%riverpumping /= "") then
            call set_value(child, "river-pumping", self%filenames%riverpumping)
        endif

        if (self%filenames%groundwaterobs /= "") then
            call set_value(child, "groundwater-observation", self%filenames%groundwaterobs)
        endif

        if (self%filenames%groundwaterpumping /= "") then
            call set_value(child, "groundwater-pumping", self%filenames%groundwaterpumping)
        endif

    end subroutine dump_to_toml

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

end module mod_common_record