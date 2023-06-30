module mod_basin_record
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit
    use serde_class, only : serde_record
    use serde_error
    use tomlf
    use sorting

    use mod_pumping
    use mod_thornthwaite_reservoir
    use mod_edijatno_reservoir
    use mod_transfer_reservoir
    use mod_groundwater_reservoir
    use mod_snow_reservoir
    use mod_groundwater
    use mod_basin
    use mod_tree
    use mod_correction
    use mod_parameter
    use mod_overflow
    use mod_storage
    use mod_river
    use mod_gw_halflife
    use mod_degree_day

    implicit none
    private

    public :: basin_record
 
    type childsptr
      type(toml_table), pointer :: p
    end type childsptr
    type, extends(serde_record) :: basin_record
        type(tree) :: basin_tree
    contains
        procedure :: load_from_toml
        procedure :: dump_to_toml
        procedure :: dump_basin
        procedure :: write_basin_parameter
        procedure :: write_basin_logical
        procedure :: write_basin_string
        procedure :: write_basin_real
        procedure :: write_basin_meteo
    end type basin_record

contains

    subroutine load_from_toml(self, table, context, error)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "basin", child, stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read basin", origin, "expected table"))
            return
        end if
        call read_basins(context, error, self%basin_tree, child)
        if (allocated(error)) return

    end subroutine load_from_toml

    subroutine read_basins(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(tree), intent(inout) :: input
        type(toml_table), intent(inout) :: table

        type(toml_key), allocatable :: list(:)
        type(toml_table), pointer :: child

        integer :: stat, origin
        integer :: i
        integer :: ipos
        logical :: is_basin

        call table%get_keys(list)

        do i = 1, size(list)
            call get_value(table, list(i)%key, child, stat=stat, origin=origin)
            if (stat /= 0) then
                call fatal_error(error, context%report( &
                    "Cannot read "//list(i)%key, origin, "expected table"))
                return
            end if
            if (list(i)%key == 'all') then
                call read_basin(context, error, input%basins, child)
                if (allocated(error)) return
            endif
        enddo

        do i = 1, size(list)
            is_basin = .false.
            call get_value(table, list(i)%key, child, stat=stat, origin=origin)
            if (stat /= 0) then
                call fatal_error(error, context%report( &
                    "Cannot read "//list(i)%key, origin, "expected table"))
                return
            end if
            if (list(i)%key /= 'all') then
                call basin_exists(input, list(i)%key, is_basin, ipos)
                if (is_basin) then
                    call read_basin(context, error, input%basins(ipos:ipos), child)
                    if (allocated(error)) return
                else
                    write(stdout, *) "Warning: basin ", list(i)%key, " not found"
                endif
            endif
        enddo
    end subroutine read_basins

    subroutine basin_exists(basin_tree, str, is_basin, num)
        type(tree), intent(inout) :: basin_tree

        character(len=*), intent(in) :: str
        logical, intent(out) :: is_basin
        integer, intent(out) :: num

        integer :: i
        integer :: ierr
        logical, allocatable :: mask(:)

        allocate(mask(basin_tree%nbasin))

        read(str, *, iostat=ierr) num

        if (ierr == 0) then
            mask = num == basin_tree%basins(:)%id_basin
            is_basin = any(mask)
            if (is_basin) then
                num = findloc(basin_tree%basins(:)%id_basin, num, dim=1)
            endif
        else
            do i=1, basin_tree%nbasin
                if (str == basin_tree%basins(i)%name) then
                    is_basin = .true.
                    num = i
                    exit
                endif
            enddo
        endif

        deallocate(mask)
    end subroutine basin_exists

    subroutine read_basin(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(basin), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "river", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read river", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_river(context, error, input%river, child)
            if (allocated(error)) return
        end if

        call get_value(table, "meteo", child, origin=origin)
            ! "meteo" requested since zones and weights need to be allocated.
        if (.not. associated(child)) then
            call fatal_error(error, context%report( &
                "Cannot read meteo", origin, "expected table"))
            return
        end if
        call read_meteo(context, error, input, child)
        if (allocated(error)) return

        call get_value(table, "thornthwaite", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read thornthwaite", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_thornthwaite(context, error, input%thornthwaite, child)
            if (allocated(error)) return
        end if

        call get_value(table, "progressive", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read progressive", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_edijatno(context, error, input%edijatno, child)
            if (allocated(error)) return
        end if

        call get_value(table, "transfer", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read transfer", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_transfer(context, error, input%transfer, child)
            if (allocated(error)) return
        end if

        call get_value(table, "correction", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read correction", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_correction(context, error, input%correction, child)
            if (allocated(error)) return
        end if

        call get_value(table, "pumping", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read pumping", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_pumping(context, error, input%pumping, child)
            if (allocated(error)) return
        end if

        call get_value(table, "groundwater", child, stat=stat, origin=origin)
            ! Requested since groundwater reservoirs need to be allocated.
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read groundwater", origin, "expected table"))
            return
        end if
        call read_groundwater(context, error, input%gw, child)
        if (allocated(error)) return

        call get_value(table, "snow", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read snow", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_snow(context, error, input%snow, child)
            if (allocated(error)) return
        end if

    end subroutine read_basin

    subroutine read_snow(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(snow_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "soil-melting", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read soil-melting", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%soil_melting, child)
            if (allocated(error)) return
        end if

        call get_value(table, "maximum-retention", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read maximum-retention", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%max_retention, child)
            if (allocated(error)) return
        end if

        call get_value(table, "degree-day", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read degree-day", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_degree_day(context, error, input%degree_day, child)
            if (allocated(error)) return
        end if

        call get_value(table, "correction", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read correction", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_snow_correction(context, error, input%correction, child)
            if (allocated(error)) return
        end if
    end subroutine read_snow

    subroutine read_snow_correction(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(snow_correction), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "temperature", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read temperature", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%temperature, child)
            if (allocated(error)) return
        end if

        call get_value(table, "evaporation", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read evaporation", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%evaporation, child)
            if (allocated(error)) return
        end if

        call get_value(table, "rainfall-melting", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read rainfall-melting", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%rainfall_melting, child)
            if (allocated(error)) return
        end if
    end subroutine

    subroutine read_degree_day(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(degree_day), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "coefficient", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read coefficient", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if

        call get_value(table, "temperature", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read temperature", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%temperature, child)
            if (allocated(error)) return
        end if
    end subroutine read_degree_day

    subroutine read_river(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(river), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin
        integer :: i
        real :: val
        type(toml_key), allocatable :: list(:)

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == 'weight') then
                call get_value(table, "weight", val, stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read weight", origin, "expected real val"))
                    return
                end if
                input(:)%weight = val
            endif
        enddo

        call get_value(table, "area", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read area", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%area, child)
            if (allocated(error)) return
        end if

        call get_value(table, "minimum-riverflow", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read minimum-riverflow", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%minimum_riverflow, child)
            if (allocated(error)) return
        end if

        call get_value(table, "concentration-time", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read concentration-time", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%concentration%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, "propagation-time", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read propagation-time", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%propagation%time, child)
            if (allocated(error)) return
        end if
    end subroutine read_river

    subroutine read_groundwater(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(groundwater), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        integer :: i, j

        integer :: n
        integer :: m
        real :: val
        integer :: val_int
        character(len=1024) :: message
        integer, allocatable :: nums(:)
        character(len=1000) :: str
        type(groundwater_reservoir), allocatable :: res_save(:)

        n = 0
        m = 0

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == "weight") then
                call get_value(table, "weight", val, &
                    stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read weight", origin, "expected real value"))
                    return
                end if
                input(:)%weight = val
            endif
            if (list(i)%key == "watertable-reservoir") then
                call get_value(table, "watertable-reservoir", val_int, &
                    stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read watertable-reservoir", origin, "expected real value"))
                    return
                end if
                input(:)%watertable_reservoir = val_int
            endif
        enddo

        call get_value(table, "storage", child, requested=.false., &
            stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read storage", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_storage(context, error, input%storage, child)
            if (allocated(error)) return
        end if

        call get_value(table, "baselevel", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read baselvel", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%base_level, child)
            if (allocated(error)) return
        end if


        do i = 1, size(list)
            read(list(i)%key, *, iostat=stat) m
            if (stat == 0) then
                n = n + 1
            endif
        enddo
            ! Count the number of groundwater reservoir n

        if (n /= 0) then

            allocate(nums(n))
            n = 0
            do i = 1, size(list)
                read(list(i)%key, *, iostat=stat) m
                if (stat == 0) then
                    n = n + 1
                    nums(n) = m
                endif
            enddo
                ! size(nums) = number of gw reservoirs

            call sort_int(nums, size(nums))
            do i = 1, size(nums)
                if (i /= nums(i)) then
                    call fatal_error(error, &
                        "Error in the numeration of groundwater reservoirs")
                    return
                endif
            enddo

            do i = 1, size(input)
                if (.not. any(input(i)%watertable_reservoir == nums(:))) then
                    write(message, "(A, I0, A)") "Error: watertable-reservoir number", &
                        input(i)%watertable_reservoir, &
                        "not defined"
                    call fatal_error(error, trim(message))
                    return
                endif
                if (allocated(input(i)%res)) then
                    if (size(input(i)%res) < size(nums)) then
                        allocate(res_save(size(input(i)%res)))
                        res_save(:) = input(i)%res(:)
                        deallocate(input(i)%res)
                        allocate(input(i)%res(size(nums)))
                        input(i)%res(:size(res_save)) = res_save
                        deallocate(res_save)
                    endif
                else
                    allocate(input(i)%res(size(nums)))
                endif
            enddo
                ! Allocate gw reservoirs
            
            do i = 1, size(nums)
                write(str, '(I0)') nums(i)
                call get_value(table, trim(str), child, requested=.false., stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read "//trim(str), origin, "expected table"))
                    return
                end if
                if (associated(child)) then
                    do j = 1, size(input)
                        call read_groundwater_reservoir(context, error, input(j)%res(i:i), child)
                        if (allocated(error)) return
                    enddo
                end if
            enddo
            deallocate(nums)
        else
            do i = 1, size(input)
                if (.not. allocated(input(i)%res)) then
                    allocate(input(i)%res(1))
                endif
            enddo
        endif
    end subroutine read_groundwater

    subroutine read_groundwater_reservoir(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(groundwater_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table
        integer :: stat, origin

        type(toml_table), pointer :: child

        call get_value(table, "halflife-baseflow", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read halflife-baseflow", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%halflife%tbaseflow, child)
            if (allocated(error)) return
        end if

        call get_value(table, "halflife-drainage", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read halflife-drainage", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%halflife%tdrain, child)
            if (allocated(error)) return
        end if

        call get_value(table, "exchanges", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read exchanges", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%exchanges, child)
            if (allocated(error)) return
        end if

        call get_value(table, "overflow", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read overflow", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_overflow(context, error, input%overflow, child)
            if (allocated(error)) return
        end if
    end subroutine read_groundwater_reservoir

    subroutine read_storage(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(storage), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        integer :: i
        logical :: toggle

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == "regression") then
                call get_value(table, "regression", toggle, &
                    stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read regression", origin, "expected boolean value"))
                    return
                end if
                input(:)%regression = toggle
            endif
        enddo

        call get_value(table, "coefficient", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read coefficient", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if
    end subroutine read_storage

    subroutine read_meteo(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(basin), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_array), pointer :: array

        integer :: stat, origin

        call get_value(table, "columns", array, requested=.false., stat=stat, origin=origin)
            ! Requested = .false. since array can be unassociated
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read columns", origin, "expected arrays"))
            return
        end if
        call read_zones(context, input, array)

        call get_value(table, "weights", array, requested=.false., stat=stat, origin=origin)
            ! Requested = .false. since array can be unassociated
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read weights", origin, "expected arrays"))
            return
        end if
        call read_weights(context, input, array)

    end subroutine read_meteo

    subroutine read_zones(context, input, array)
        type(toml_context), intent(out) :: context
        type(basin), intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin
        integer :: i

        do i = 1, size(input)
            if (associated(array)) then
                call get_value(array, input(i)%meteo%zones)
            else if (.not. allocated(input(i)%meteo%zones)) then
                allocate(input(i)%meteo%zones(1))
                input(i)%meteo%zones(1) = input(i)%ibasin
            endif
        enddo
    end subroutine read_zones

    subroutine read_weights(context, input, array)
        type(toml_context) :: context
        type(basin), intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin
        integer :: i

        do i = 1, size(input)
            if (associated(array)) then
                call get_value(array, input(i)%meteo%weights)
            else if (.not. allocated(input(i)%meteo%weights)) then
                allocate(input(i)%meteo%weights(1))
                input(i)%meteo%weights(1) = 1.
            endif
        enddo
    end subroutine read_weights

    subroutine read_pumping(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(pumping), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "river", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read river", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_pumping_river(context, error, input%river, child)
            if (allocated(error)) return
        end if

        call get_value(table, "groundwater", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read groundwater", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_pumping_river(context, error, input%gw, child)
            if (allocated(error)) return
        end if
    end subroutine read_pumping

    subroutine read_pumping_river(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(pumping_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "coefficient", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read coefficient", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if

        call get_value(table, "halflife-rise", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read halflife-rise", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%halflife_rise%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, "halflife-fall", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read halflife-fall", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%halflife_fall%time, child)
            if (allocated(error)) return
        end if

    end subroutine read_pumping_river

    subroutine read_correction(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(correction), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "area", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read area", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%area, child)
            if (allocated(error)) return
        end if

        call get_value(table, "rainfall", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read rainfall", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%rainfall, child)
            if (allocated(error)) return
        end if

        call get_value(table, "pet", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read pet", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%pet, child)
            if (allocated(error)) return
        end if
    end subroutine read_correction

    subroutine read_thornthwaite(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(thornthwaite_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "capacity", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read capacity", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%capacity, child)
            if (allocated(error)) return
        end if
    end subroutine read_thornthwaite

    subroutine read_edijatno(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(edijatno_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        logical :: toggle
        integer :: i

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == "pet-decrease") then
                call get_value(table, "pet-decrease", toggle, stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read pet-decrease", origin, "expected boolean value"))
                    return
                end if
                input(:)%pet_decrease = toggle
            endif
        enddo

        call get_value(table, "capacity", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read capacity", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%capacity, child)
            if (allocated(error)) return
        end if
    end subroutine read_edijatno

    subroutine read_transfer(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(transfer_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, "runoff-seepage", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read runoff-seepage", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%runoffseepage, child)
            if (allocated(error)) return
        end if

        call get_value(table, "halflife-seepage", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read halflife-seepage", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%halflife%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, "overflow", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read overflow", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_overflow(context, error, input%overflow, child)
            if (allocated(error)) return
        end if
    end subroutine read_transfer

    subroutine read_overflow(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(overflow), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        integer :: i
        integer :: stat, origin
        character(len=:), allocatable :: loss

        call get_value(table, "halflife", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read halflife", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%halflife%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, "threshold", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read threshold", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%threshold, child)
            if (allocated(error)) return
        end if

        call table%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "loss") then
                call get_value(table, "loss", loss, stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read loss", origin, "expected string value"))
                    return
                end if
                input%loss = loss
            endif
        enddo
    end subroutine read_overflow

    subroutine read_parameter(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(parameter), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer ::  child

        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        integer :: i
        real :: val

        call table%get_keys(list)

        do i = 1, size(list)
            call get_value(table, list(i)%key, val, stat=stat, origin=origin)
            if (stat /= 0) then
                call fatal_error(error, context%report( &
                    "Cannot read "//list(i)%key, origin, "expected real value"))
                return
            end if

            if (list(i)%key == 'value') then
                input(:)%value = val
            else if (list(i)%key == 'opti') then
                input(:)%opti = val
            else if (list(i)%key == 'min') then
                input(:)%min  = val
            else if (list(i)%key == 'max') then
                input(:)%max  = val
            endif
        enddo

    end subroutine read_parameter

    subroutine dump_basin(self, unit)
        class(basin_record), intent(inout) :: self
        integer, intent(in) :: unit

        call self%dump(unit)
    end subroutine dump_basin

    subroutine dump_to_toml(self, table)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child, child2, child3
        type(basin) :: def
        type(groundwater_reservoir), allocatable :: para(:)

        integer :: i, j, num, pnum, inum, index
        integer, allocatable :: indexes(:)
        character(len=1000) :: tmp

        allocate(def%gw%res(1))

        associate(b => self%basin_tree%basins)

        call get_value(table, "basin", child)
        child%implicit = .true.

        call self%write_basin_meteo(child, b)

        call self%write_basin_real( &
            child, b%river%weight, &
            (/"river", "weight"/), &
            def%river%weight &
        )
        call self%write_basin_parameter( &
            child, b%river%area, &
            (/"river", "area"/), &
            def%river%area &
        )
        call self%write_basin_parameter( &
            child, b%river%minimum_riverflow, &
            (/"river", "minimum-riverflow"/), &
            def%river%minimum_riverflow &
        )
        call self%write_basin_parameter( &
            child, b%river%concentration%time, &
            (/"river", "concentration-time"/), &
            def%river%concentration%time &
        )
        call self%write_basin_parameter( &
            child, b%river%propagation%time, &
            (/"river", "propagation-time"/), &
            def%river%propagation%time &
        )

        call self%write_basin_parameter( &
            child, b%thornthwaite%capacity, &
            (/"thornthwaite", "capacity"/), &
            def%thornthwaite%capacity &
        )

        call self%write_basin_logical( &
            child, b%edijatno%pet_decrease, &
            (/"progressive", "pet-decrease"/), &
            def%edijatno%pet_decrease &
        )
        call self%write_basin_parameter( &
            child, b%edijatno%capacity, &
            (/"progressive", "capacity"/), &
            def%edijatno%capacity &
        )

        call self%write_basin_parameter( &
            child, b%correction%area, &
            (/"correction", "area"/), &
            def%correction%area &
        )
        call self%write_basin_parameter( &
            child, b%correction%rainfall, &
            (/"correction", "rainfall"/), &
            def%correction%rainfall &
        )
        call self%write_basin_parameter( &
            child, b%correction%pet, &
            (/"correction", "pet"/), &
            def%correction%pet &
        )

        call self%write_basin_parameter( &
            child, b%transfer%runoffseepage, &
            (/"transfer", "runoff-seepage"/), &
            def%transfer%runoffseepage &
        )
        call self%write_basin_parameter( &
            child, b%transfer%halflife%time, &
            (/"transfer", "halflife-seepage"/), &
            def%transfer%halflife%time &
        )
        call self%write_basin_string( &
            child, b%transfer%overflow%loss, &
            (/"transfer", "overflow", "loss"/), &
            def%transfer%overflow%loss &
        )
        call self%write_basin_parameter( &
            child, b%transfer%overflow%threshold, &
            (/"transfer", "overflow", "threshold"/), &
            def%transfer%overflow%threshold &
        )
        call self%write_basin_parameter( &
            child, b%transfer%overflow%halflife%time, &
            (/"transfer", "overflow", "halflife"/), &
            def%transfer%overflow%halflife%time &
        )

        call self%write_basin_real( &
            child, b%gw%weight, &
            (/"groundwater", "weight"/), &
            def%gw%weight &
        )
        call self%write_basin_parameter( &
            child, b%gw%base_level, &
            (/"groundwater", "baselevel"/), &
            def%gw%base_level &
        )
        call self%write_basin_logical( &
            child, b%gw%storage%regression, &
            (/"groundwater", "storage", "regression"/), &
            def%gw%storage%regression &
        )
        call self%write_basin_parameter( &
            child, b%gw%storage%coefficient, &
            (/"groundwater", "storage", "coefficient"/), &
            def%gw%storage%coefficient &
        )

        allocate(para(self%basin_tree%nbasin))

        do i = 1, self%basin_tree%ngw_reservoir
            do j = 1, self%basin_tree%nbasin
                if (i <= size(b(j)%gw%res)) then
                    para(j) = b(j)%gw%res(i)
                else
                    para(j) = def%gw%res(1)
                endif
            enddo
            write(tmp, "(I0)") i
            call self%write_basin_parameter( &
                child, para%halflife%tbaseflow, &
                (/"groundwater", trim(tmp), "halflife-baseflow"/), &
                def%gw%res(1)%halflife%tbaseflow &
            )
            call self%write_basin_parameter( &
                child, para%halflife%tdrain, &
                (/"groundwater", trim(tmp), "halflife-drainage"/), &
                def%gw%res(1)%halflife%tdrain &
            )
            call self%write_basin_parameter( &
                child, para%exchanges, &
                (/"groundwater", trim(tmp), "exchanges"/), &
                def%gw%res(1)%exchanges &
            )
            call self%write_basin_parameter( &
                child, para%overflow%threshold, &
                (/"groundwater", "overflow", "threshold"/), &
                def%gw%res(1)%overflow%threshold &
            )
            call self%write_basin_parameter( &
                child, para%overflow%halflife%time, &
                (/"groundwater", "overflow", "halflife"/), &
                def%gw%res(1)%overflow%halflife%time &
            )
        enddo

        call self%write_basin_parameter( &
            child, b%snow%correction%temperature, &
            (/"snow", "correction", "temperature"/), &
            def%snow%correction%temperature &
        )
        call self%write_basin_parameter( &
            child, b%snow%correction%evaporation, &
            (/"snow", "correction", "evaporation"/), &
            def%snow%correction%evaporation &
        )
        call self%write_basin_parameter( &
            child, b%snow%correction%rainfall_melting, &
            (/"snow", "correction", "rainfall-melting"/), &
            def%snow%correction%rainfall_melting &
        )
        call self%write_basin_parameter( &
            child, b%snow%degree_day%coefficient, &
            (/"snow", "degree-day", "coefficient"/), &
            def%snow%degree_day%coefficient &
        )
        call self%write_basin_parameter( &
            child, b%snow%degree_day%temperature, &
            (/"snow", "degree-day", "temperature"/), &
            def%snow%degree_day%temperature &
        )
        call self%write_basin_parameter( &
            child, b%snow%max_retention, &
            (/"snow", "maximum-retention"/), &
            def%snow%max_retention &
        )
        call self%write_basin_parameter( &
            child, b%snow%soil_melting, &
            (/"snow", "soil-melting"/), &
            def%snow%soil_melting &
        )

        call self%write_basin_parameter( &
            child, b%pumping%river%coefficient, &
            (/"pumping", "river", "coefficient"/), &
            def%pumping%river%coefficient &
        )
        call self%write_basin_parameter( &
            child, b%pumping%river%halflife_rise%time, &
            (/"pumping", "river", "halflife-rise"/), &
            def%pumping%river%halflife_rise%time &
        )
        call self%write_basin_parameter( &
            child, b%pumping%river%halflife_fall%time, &
            (/"pumping", "river", "halflife-fall"/), &
            def%pumping%river%halflife_fall%time &
        )

        call self%write_basin_parameter( &
            child, b%pumping%gw%coefficient, &
            (/"pumping", "groundwater", "coefficient"/), &
            def%pumping%gw%coefficient &
        )
        call self%write_basin_parameter( &
            child, b%pumping%gw%halflife_rise%time, &
            (/"pumping", "groundwater", "halflife-rise"/), &
            def%pumping%gw%halflife_rise%time &
        )
        call self%write_basin_parameter( &
            child, b%pumping%gw%halflife_fall%time, &
            (/"pumping", "groundwater", "halflife-fall"/), &
            def%pumping%gw%halflife_fall%time &
        )


        end associate
    end subroutine dump_to_toml

    subroutine write_basin_meteo(self, table, input)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(basin), intent(in) :: input(:)

        character(len=1000) :: label
        integer :: i

        do i = 1, size(input)
            if (allocated(input(i)%meteo%zones)) then
                write(label, "(I0)") input(i)%ibasin
                call write_inline_array(&
                    table, label, &
                    (/"meteo", "columns"/), &
                    [real(input(i)%ibasin)], &
                    input(i)%meteo%zones &
                )
            endif
        enddo
    end subroutine write_basin_meteo

    subroutine write_basin_parameter(self, table, input, fields, def)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(parameter), intent(in) :: input(:)
        character(len=*), intent(in) :: fields(:)
        type(parameter), intent(in) :: def

        integer :: i, num, pnum, inum, index
        integer, allocatable :: indexes(:)
        character(len=1000) :: label
        type(parameter) :: all

        call count_basins_real(input(:)%value, pnum, indexes)
        if (pnum > 1 .or. size(input) == 1) then
            write(label, "(A)") "all"
            call write_inline_parameter(table, label, fields, def, input(indexes(1)))
            all = input(indexes(1))
        else
            all = def
        endif
        do i = 1, size(input)
            if (.not. any(indexes == i) .and. size(input) /= 1) then
                write(label, "(I0)") self%basin_tree%basins(i)%ibasin
                call write_inline_parameter(table, label, fields, all, input(i))
            endif
        enddo
    end subroutine write_basin_parameter

    subroutine write_basin_string(self, table, input, fields, def)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: input(:)
        character(len=*), intent(in) :: fields(:)
        character(len=*), intent(in) :: def

        integer :: i, num, pnum, inum, index
        integer, allocatable :: indexes(:)
        character(len=1000) :: label

        call count_basins_string(input(:), pnum, indexes)
        if (pnum > 1 .or. size(input) == 1) then
            write(label, "(A)") "all"
            call write_inline_string(table, label, fields, def, input(indexes(1)))
        endif
        do i = 1, size(input)
            if (.not. any(indexes == i) .and. size(input) /= 1) then
                write(label, "(I0)") self%basin_tree%basins(i)%ibasin
                call write_inline_string(table, label, fields, def, input(i))
            endif
        enddo
    end subroutine write_basin_string

    subroutine write_basin_real(self, table, input, fields, def)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        real, intent(in) :: input(:)
        character(len=*), intent(in) :: fields(:)
        real, intent(in) :: def

        integer :: i, num, pnum, inum, index
        integer, allocatable :: indexes(:)
        character(len=1000) :: label

        call count_basins_real(input(:), pnum, indexes)
        if (pnum > 1 .or. size(input) == 1) then
            write(label, "(A)") "all"
            call write_inline_real(table, label, fields, def, input(indexes(1)))
        endif
        do i = 1, size(input)
            if (.not. any(indexes == i) .and. size(input) /= 1) then
                write(label, "(I0)") self%basin_tree%basins(i)%ibasin
                call write_inline_real(table, label, fields, def, input(i))
            endif
        enddo
    end subroutine write_basin_real

    subroutine write_basin_logical(self, table, input, fields, def)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        logical, intent(in) :: input(:)
        character(len=*), intent(in) :: fields(:)
        logical, intent(in) :: def

        integer :: i, num, pnum, inum, index
        integer, allocatable :: indexes(:)
        character(len=1000) :: label

        call count_basins_logical(input(:), pnum, indexes)
        if (pnum > 1 .or. size(input) == 1) then
            write(label, "(A)") "all"
            call write_inline_logical(table, label, fields, def, input(indexes(1)))
        endif
        do i = 1, size(input)
            if (.not. any(indexes == i) .and. size(input) /= 1) then
                write(label, "(I0)") self%basin_tree%basins(i)%ibasin
                call write_inline_logical(table, label, fields, def, input(i))
            endif
        enddo
    end subroutine write_basin_logical

    subroutine write_inline_parameter(table, label, key, def, new)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=*), intent(in) :: key(:)
        type(parameter), intent(in) :: def
        type(parameter), intent(in) :: new

        integer :: i

        type(childsptr), allocatable :: childs(:)

        allocate(childs(size(key) + 1))

        if (.not. (def == new)) then
            call get_value(table, trim(label), childs(1)%p)
            do i = 1, size(key)
                call get_value(childs(i)%p, trim(key(i)), childs(i + 1)%p)
            enddo
            childs(size(key) + 1)%p%implicit = .true.
            childs(size(key) + 1)%p%inline = .true.
            call write_parameter(childs(size(key) + 1)%p, def, new)
        endif
    end subroutine write_inline_parameter

    subroutine write_inline_string(table, label, key, def, new)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=*), intent(in) :: key(:)
        character(len=*), intent(in) :: def
        character(len=*), intent(in) :: new

        integer :: i

        type(childsptr), allocatable :: childs(:)

        allocate(childs(size(key) + 1))

        if (trim(def) /= trim(new)) then
            call get_value(table, trim(label), childs(1)%p)

            do i = 1, size(key) - 1
                call get_value(childs(i)%p, trim(key(i)), childs(i + 1)%p)
            enddo
            childs(size(key))%p%implicit = .true.
            call set_value(childs(size(key))%p, trim(key(size(key))),  trim(new))
        endif
    end subroutine write_inline_string

    subroutine write_inline_real(table, label, key, def, new)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=*), intent(in) :: key(:)
        real, intent(in) :: def
        real, intent(in) :: new

        integer :: i

        type(childsptr), allocatable :: childs(:)

        allocate(childs(size(key) + 1))

        if (def /= new) then
            call get_value(table, trim(label), childs(1)%p)

            do i = 1, size(key) - 1
                call get_value(childs(i)%p, trim(key(i)), childs(i + 1)%p)
            enddo
            childs(size(key))%p%implicit = .true.
            call set_value(childs(size(key))%p, trim(key(size(key))),  new)
        endif
    end subroutine write_inline_real

    subroutine write_inline_logical(table, label, key, def, new)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=*), intent(in) :: key(:)
        logical, intent(in) :: def
        logical, intent(in) :: new

        integer :: i

        type(childsptr), allocatable :: childs(:)

        allocate(childs(size(key) + 1))

        if (def /= new) then
            call get_value(table, trim(label), childs(1)%p)

            do i = 1, size(key) - 1
                call get_value(childs(i)%p, trim(key(i)), childs(i + 1)%p)
            enddo
            childs(size(key))%p%implicit = .true.
            call set_value(childs(size(key))%p, trim(key(size(key))),  new)
        endif
    end subroutine write_inline_logical

    subroutine write_inline_array(table, label, key, def, new)
        type(toml_table), intent(inout) :: table
        character(len=*), intent(in) :: label
        character(len=*), intent(in) :: key(:)
        real, intent(in) :: def(:)
        real, intent(in) :: new(:)

        integer :: i

        type(childsptr), allocatable :: childs(:)
        type(toml_array), pointer :: array

        allocate(childs(size(key)))

        if (any(def /= new)) then
            call get_value(table, trim(label), childs(1)%p)

            do i = 1, size(key) - 1
                call get_value(childs(i)%p, trim(key(i)), childs(i + 1)%p)
            enddo
            childs(size(key))%p%implicit = .true.
            call get_value(childs(size(key))%p, key(size(key)),  array)
            call set_value(array, new)
        endif
        deallocate(childs)
    end subroutine write_inline_array

    subroutine write_parameter(table, old_input, new_input)
        type(toml_table), intent(inout) :: table
        type(parameter), intent(in) :: old_input
        type(parameter), intent(in) :: new_input

        if (old_input%value /= new_input%value) then
            call set_value(table, "value", anint(new_input%value * 1e5)/1e5)
        endif
        if (old_input%min /= new_input%min) then
            call set_value(table, "min", anint(new_input%min * 1e5)/1e5)
        endif
        if (old_input%max /= new_input%max) then
            call set_value(table, "max", anint(new_input%max * 1e5)/1e5)
        endif
        if (old_input%opti /= new_input%opti) then
            call set_value(table, "opti", int(new_input%opti))
        endif
        if (old_input%sameas /= new_input%sameas) then
            call set_value(table, "sameas", int(new_input%sameas))
        endif
    end subroutine

    subroutine count_basins_string(values, pnum, indexes)
        character(len=*), intent(in) :: values(:)
        integer, intent(out) :: pnum
        integer, allocatable, intent(out) :: indexes(:)
        logical, allocatable :: mask(:)

        integer :: i, num, inum, index

        pnum = 1
        inum = 1
        do i = 1, size(values)
            num = count(values(:) == values(i))
            if (num > pnum) then
                pnum = num
                inum = i
            endif
        enddo

        allocate(indexes(pnum))
        allocate(mask(size(values)))
        mask(:) = .true.
        indexes(:) = 0
        if (pnum > 1 .or. size(values) == 1) then
            index = 0
            do i = 1, pnum
                index = findloc(values(:) == values(inum), .true., mask=mask, dim=1)
                mask(index) = .false.
                indexes(i) = index
            enddo
        endif
    end subroutine count_basins_string

    subroutine count_basins_real(values, pnum, indexes)
        real, intent(in) :: values(:)
        integer, intent(out) :: pnum
        integer, allocatable, intent(out) :: indexes(:)

        integer :: i, num, inum, index
        logical, allocatable :: mask(:)

        pnum = 1
        inum = 1
        do i = 1, size(values)
            num = count(values(:) == values(i))
            if (num > pnum) then
                pnum = num
                inum = i
            endif
        enddo

        allocate(indexes(pnum))
        allocate(mask(size(values)))
        mask(:) = .true.
        indexes(:) = 0
        if (pnum > 1 .or. size(values) == 1) then
            index = 0
            do i = 1, pnum
                index = findloc(values(:) == values(inum), .true., mask=mask, dim=1)
                mask(index) = .false.
                indexes(i) = index
            enddo
        endif
    end subroutine count_basins_real

    subroutine count_basins_logical(values, pnum, indexes)
        logical, intent(in) :: values(:)
        integer, intent(out) :: pnum
        integer, allocatable, intent(out) :: indexes(:)
        logical, allocatable :: mask(:)

        integer :: i, num, inum, index

        pnum = 1
        inum = 1
        do i = 1, size(values)
            num = count(values(:) == values(i))
            if (num > pnum) then
                pnum = num
                inum = i
            endif
        enddo

        allocate(indexes(pnum))
        allocate(mask(size(values)))
        mask(:) = .true.
        indexes(:) = 0
        if (pnum > 1 .or. size(values) == 1) then
            index = 0
            do i = 1, pnum
                index = findloc(values(:) == values(inum), .true., mask=mask, dim=1)
                mask(index) = .false.
                indexes(i) = index
            enddo
        endif
    end subroutine count_basins_logical

end module mod_basin_record