!> Definition of configuration data with serde properties.
!> Each data record knows how to serialize and deserialize itself.
module serde_class
    use iso_fortran_env, only : stderr => error_unit
    use tomlf, only : toml_table, toml_error, toml_load, toml_serializer, &
        toml_context
    use serde_error

    implicit none
    private

    public :: serde_record

    type, abstract :: serde_record

    contains

        generic :: load => load_from_file, load_from_unit, load_from_toml
        procedure :: load_from_file
        procedure, private :: load_from_unit
        procedure(load_from_toml), deferred :: load_from_toml
        generic :: dump => dump_to_file, dump_to_unit, dump_to_toml
        procedure, private :: dump_to_file
        procedure, private :: dump_to_unit
        procedure(dump_to_toml), deferred :: dump_to_toml
    end type serde_record

    abstract interface
        subroutine load_from_toml(self, table, context, error)
          import :: serde_record, toml_table, toml_context, error_type
            class(serde_record), intent(inout) :: self
            type(toml_table), intent(inout) :: table
            type(toml_context), intent(out) :: context
            type(error_type), allocatable, intent(out) :: error
        end subroutine load_from_toml
        subroutine dump_to_toml(self, table)
            import :: serde_record, toml_table, error_type
            class(serde_record), intent(inout) :: self
            type(toml_table), intent(inout) :: table
        end subroutine dump_to_toml
    end interface

contains

    subroutine load_from_file(self, file, context, error)
        class(serde_record), intent(inout) :: self
        character(len=*), intent(in) :: file
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error

        type(toml_error), allocatable :: parse_error
        type(toml_table), allocatable :: table

        call toml_load(table, file, error=parse_error)

        if (allocated(parse_error)) then
            allocate(error)
            call move_alloc(parse_error%message, error%message)
            return
        end if

        call self%load(table, context, error)
        if (allocated(error)) return
    end subroutine load_from_file

    subroutine load_from_unit(self, unit, context, error)
        class(serde_record), intent(inout) :: self
        integer, intent(in) :: unit
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error

        type(toml_error), allocatable :: parse_error
        type(toml_table), allocatable :: table

        call toml_load(table, unit, error=parse_error)

        if (allocated(parse_error)) then
            allocate(error)
            call move_alloc(parse_error%message, error%message)
            return
        end if

        call self%load(table, context, error)
        if (allocated(error)) return
    end subroutine load_from_unit

    subroutine dump_to_file(self, file)
        class(serde_record), intent(inout) :: self
        character(len=*), intent(in) :: file

        integer :: unit

        open(file=file, newunit=unit)
        call self%dump(unit)
        close(unit)
    end subroutine dump_to_file

    subroutine dump_to_unit(self, unit)
        class(serde_record), intent(inout) :: self
        integer, intent(in) :: unit

        type(toml_table) :: table
        type(toml_serializer) :: ser

        table = toml_table()
        ser = toml_serializer(unit)

        call self%dump(table)

        call table%accept(ser)
    end subroutine dump_to_unit

end module serde_class