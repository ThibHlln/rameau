module mod_basin_record
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit
    use serde_class, only : serde_record
    use serde_error
    use tomlf
    use stdlib_sorting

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

    use mod_maxcount
    use mod_write_value

    implicit none
    private

    public :: basin_record
    
    type, extends(serde_record) :: basin_record
        type(tree) :: basin_tree
    contains
        procedure :: load_from_toml
        procedure :: dump_to_toml
        procedure :: dump_basin
        procedure, private :: create_all_basin
        procedure, private :: write_basin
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

        call get_value(table, "melting", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read melting", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%soil_melting, child)
            if (allocated(error)) return
        end if

        call get_value(table, "retention", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read retention", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%max_retention, child)
            if (allocated(error)) return
        end if

        call get_value(table, "degreeday", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read degreeday", origin, "expected table"))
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

        call get_value(table, "pet", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read pet", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%evaporation, child)
            if (allocated(error)) return
        end if

        call get_value(table, "rainfall", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read rainfall", origin, "expected table"))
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

        call get_value(table, "minimum", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read minimum", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%minimum_riverflow, child)
            if (allocated(error)) return
        end if

        call get_value(table, "concentration", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read concentration", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%concentration%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, "propagation", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read propagation", origin, "expected table"))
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
            if (list(i)%key == "watertable") then
                call get_value(table, "watertable", val_int, &
                    stat=stat, origin=origin)
                if (stat /= 0) then
                    call fatal_error(error, context%report( &
                        "Cannot read watertable", origin, "expected real value"))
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

            call ord_sort(nums)
            do i = 1, size(nums)
                if (i /= nums(i)) then
                    call fatal_error(error, &
                        "Error in the numeration of groundwater reservoirs")
                    return
                endif
            enddo

            do i = 1, size(input)
                if (.not. any(input(i)%watertable_reservoir == nums(:))) then
                    write(message, "(A, I0, A)") "Error: watertable number", &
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

        call get_value(table, "runsee", child, requested=.false., stat=stat, origin=origin)
        if (stat /= 0) then
            call fatal_error(error, context%report( &
                "Cannot read runsee", origin, "expected table"))
            return
        end if
        if (associated(child)) then
            call read_parameter(context, error, input%runoffseepage, child)
            if (allocated(error)) return
        end if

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

        type(toml_table), pointer :: child

        integer :: i
        character(len=1000) :: label
        type(basin) :: abas

        call get_value(table, "basin", child)
        child%implicit = .true.

        call self%create_all_basin(abas)

        call self%write_basin(child, abas, abas, "all", .true.)
    
        do i = 1, self%basin_tree%nbasin
            write(label, "(I0)") self%basin_tree%basins(i)%ibasin
            call self%write_basin( &
                child, abas, self%basin_tree%basins(i), &
                trim(label), .false. &
            )
        enddo
    end subroutine dump_to_toml

    subroutine write_basin(self, child, abas, rbas, label, switch)
        class(basin_record), intent(inout) :: self
        type(toml_table), intent(inout) :: child
        type(basin), intent(in) :: abas
        type(basin), intent(in) :: rbas
        character(len=*), intent(in) :: label
        logical, intent(in) :: switch

        integer :: nres
        integer :: i, j
        character(len=1000) :: tmp
        type(parameter), allocatable :: ttime(:)

        associate(b => self%basin_tree%basins)

        call write_value( &
            child, trim(label), (/"meteo", "columns"/), &
            rbas%meteo%zones, &
            abas%meteo%zones, switch &
        )

        call write_value( &
            child, trim(label),  (/"meteo", "weights"/), &
            rbas%meteo%weights, &
            abas%meteo%weights, switch &
        )

        call write_value( &
            child, trim(label), (/"correction", "area"/), &
            rbas%correction%area, &
            b%correction%area, switch &
        )
        call write_value( &
            child, trim(label), (/"correction", "rainfall"/), &
            rbas%correction%rainfall, &
            b%correction%rainfall, switch &
        )
        call write_value( &
            child, trim(label), (/"correction", "pet"/), &
            rbas%correction%pet, &
            b%correction%pet, switch &
        )

        call write_value( &
            child,  trim(label), (/"river", "weight"/), &
            rbas%river%weight, &
            b%river%weight, switch &
        )
        call write_value( &
            child,  trim(label), (/"river", "area"/), &
            rbas%river%area, &
            b%river%area, switch &
        )
        call write_value( &
            child,  trim(label), (/"river", "minimum"/), &
            rbas%river%minimum_riverflow, &
            b%river%minimum_riverflow, switch &
        )
        call write_value( &
            child,  trim(label), (/"river", "concentration"/), &
            rbas%river%concentration%time, &
            b%river%concentration%time, switch &
        )
        call write_value( &
            child,  trim(label), (/"river", "propagation"/), &
            rbas%river%propagation%time, &
            b%river%propagation%time, switch &
        )

        call write_value( &
            child,  trim(label), (/"thornthwaite", "capacity"/), &
            rbas%thornthwaite%capacity, &
            b%thornthwaite%capacity, switch &
        )

        call write_value( &
            child,  trim(label), (/"progressive", "pet-decrease"/), &
            rbas%edijatno%pet_decrease, &
            b%edijatno%pet_decrease, switch &
        )
        call write_value( &
            child,  trim(label), (/"progressive", "capacity"/), &
            rbas%edijatno%capacity, &
            b%edijatno%capacity, switch &
        )

        call write_value( &
            child,  trim(label), (/"transfer", "runsee"/), &
            rbas%transfer%runoffseepage, &
            b%transfer%runoffseepage, switch &
        )
        call write_value( &
            child,  trim(label), (/"transfer", "halflife"/), &
            rbas%transfer%halflife%time, &
            b%transfer%halflife%time, switch &
        )
        call write_value( &
            child,  trim(label), (/"transfer", "overflow", "loss"/), &
            rbas%transfer%overflow%loss, &
            b%transfer%overflow%loss, switch &
        )
        call write_value( &
            child,  trim(label), (/"transfer", "overflow", "threshold"/), &
            rbas%transfer%overflow%threshold, &
            b%transfer%overflow%threshold, switch &
        )
        call write_value( &
            child,  trim(label), (/"transfer", "overflow", "halflife"/), &
            rbas%transfer%overflow%halflife%time, &
            b%transfer%overflow%halflife%time, switch &
        )

        call write_value( &
            child,  trim(label), (/"groundwater", "weight"/), &
            rbas%gw%weight, &
            b%gw%weight, switch &
        )
        call write_value( &
            child,  trim(label), (/"groundwater", "baselevel"/), &
            rbas%gw%base_level, &
            b%gw%base_level, switch &
        )
        call write_value( &
            child,  trim(label), (/"groundwater", "watertable"/), &
            rbas%gw%watertable_reservoir, &
            b%gw%watertable_reservoir, switch &
        )
        call write_value( &
            child,  trim(label), (/"groundwater", "storage", "regression"/), &
            rbas%gw%storage%regression, &
            b%gw%storage%regression, switch &
        )
        call write_value( &
            child,  trim(label), (/"groundwater", "storage", "coefficient"/), &
            rbas%gw%storage%coefficient, &
            b%gw%storage%coefficient, switch &
        )

        allocate(ttime(self%basin_tree%nbasin))
        do i = 1, size(rbas%gw%res)
            ! b%gw%res(i) is always allocated since size(rbas%gw%res) <= size(b%gw%res)
            write(tmp, "(I0)") i
            ttime = [(b(j)%gw%res(i)%halflife%tbaseflow, j = 1, size(b))]
            call write_value( &
                child,  trim(label), &
                (/"groundwater", trim(tmp), "halflife-baseflow"/), &
                rbas%gw%res(i)%halflife%tbaseflow, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%halflife%tdrain, j = 1, size(b))]
            call write_value( &
                child,  trim(label), &
                (/"groundwater", trim(tmp), "halflife-drainage"/), &
                rbas%gw%res(i)%halflife%tdrain, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%exchanges, j = 1, size(b))]
            call write_value( &
                child,  trim(label), (/"groundwater", trim(tmp), "exchanges"/), &
                rbas%gw%res(i)%exchanges, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%overflow%threshold, j = 1, size(b))]
            call write_value( &
                child,  trim(label), (/"groundwater", trim(tmp), "overflow", "threshold"/), &
                rbas%gw%res(i)%overflow%threshold, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%overflow%halflife%time, j = 1, size(b))]
            call write_value( &
                child,  trim(label), (/"groundwater", trim(tmp), "overflow", "halflife"/), &
                rbas%gw%res(i)%overflow%halflife%time, ttime, switch &
            )
        enddo

        call write_value( &
            child,  trim(label), (/"snow", "correction", "temperature"/), &
            rbas%snow%correction%temperature, &
            b%snow%correction%temperature, switch &
        )
        call write_value( &
            child,  trim(label), (/"snow", "correction", "pet"/), &
            rbas%snow%correction%evaporation, &
            b%snow%correction%evaporation, switch &
        )
        call write_value( &
            child,  trim(label), (/"snow", "correction", "rainfall"/), &
            rbas%snow%correction%rainfall_melting, &
            b%snow%correction%rainfall_melting, switch &
        )
        call write_value( &
            child,  trim(label), (/"snow", "degreeday", "coefficient"/), &
            rbas%snow%degree_day%coefficient, &
            b%snow%degree_day%coefficient, switch &
        )
        call write_value( &
            child,  trim(label), (/"snow", "degreeday", "temperature"/), &
            rbas%snow%degree_day%temperature, &
            b%snow%degree_day%temperature, switch &
        )
        call write_value( &
            child,  trim(label), (/"snow", "retention"/), &
            rbas%snow%max_retention, &
            b%snow%max_retention, switch &
        )
        call write_value( &
            child,  trim(label), (/"snow", "melting"/), &
            rbas%snow%soil_melting, &
            b%snow%soil_melting, switch &
        )

        call write_value( &
            child,  trim(label), (/"pumping", "river", "coefficient"/), &
            rbas%pumping%river%coefficient, &
            b%pumping%river%coefficient, switch &
        )
        call write_value( &
            child,  trim(label), (/"pumping", "river", "halflife-rise"/), &
            rbas%pumping%river%halflife_rise%time, &
            b%pumping%river%halflife_rise%time, switch &
        )
        call write_value( &
            child,  trim(label), (/"pumping", "river", "halflife-fall"/), &
            rbas%pumping%river%halflife_fall%time, &
            b%pumping%river%halflife_fall%time, switch &
        )

        call write_value( &
            child,  trim(label), (/"pumping", "groundwater", "coefficient"/), &
            rbas%pumping%gw%coefficient, &
            b%pumping%gw%coefficient, switch &
        )
        call write_value( &
            child,  trim(label), (/"pumping", "groundwater", "halflife-rise"/), &
            rbas%pumping%gw%halflife_rise%time, &
            b%pumping%gw%halflife_rise%time, switch &
        )
        call write_value( &
            child,  trim(label), (/"pumping", "groundwater", "halflife-fall"/), &
            rbas%pumping%gw%halflife_fall%time, &
            b%pumping%gw%halflife_fall%time, switch &
        )

        end associate
    end subroutine write_basin

    subroutine create_all_basin(self, abas)
        class(basin_record), intent(inout) :: self
        type(basin), intent(out) :: abas

        integer :: i, j
        integer :: nres

        integer, allocatable :: values(:)
        real, allocatable :: values2(:, :)
        real, allocatable :: values3(:, :)
        type(parameter), allocatable :: ttime(:)

        allocate(values(self%basin_tree%nbasin))

        associate(b => self%basin_tree%basins)

        ! Allocate zones and weights only if defined in the record
        values(:) = 0
        do i = 1, self%basin_tree%nbasin
            if (allocated(b(i)%meteo%zones)) then
                values(i) = size(b(i)%meteo%zones)
            endif
        enddo
        if (.not. (any(values(:) == 0) .and. any(values(:) /= values(1)))) then
            ! Same size for all basins
            allocate(values2(self%basin_tree%nbasin, values(1)))
            allocate(values3(self%basin_tree%nbasin, values(1)))
            do i = 1, self%basin_tree%nbasin
                values2(i, :) = b(i)%meteo%zones
                values3(i, :) = b(1)%meteo%zones
            enddo
            if (all(values2 == values3)) then
                ! Same list for all basins
                allocate(abas%meteo%zones(values(1)))
                abas%meteo%zones = int(values2(1, :))
            endif
            deallocate(values2)
            deallocate(values3)
        endif

        values(:) = 0
        do i = 1, self%basin_tree%nbasin
            if (allocated(b(i)%meteo%weights)) then
                values(i) = size(b(i)%meteo%weights)
            endif
        enddo
        if (.not. (any(values(:) == 0) .and. any(values(:) /= values(1)))) then
            ! Same size for all basins
            allocate(values2(self%basin_tree%nbasin, values(1)))
            allocate(values3(self%basin_tree%nbasin, values(1)))
            do i = 1, self%basin_tree%nbasin
                values2(i, :) = b(i)%meteo%weights
                values3(i, :) = b(1)%meteo%weights
            enddo
            if (all(values2 == values3)) then
                ! Same list for all basins
                allocate(abas%meteo%weights(values(1)))
                abas%meteo%weights = values2(1, :)
            endif
        endif

        abas%correction%area = maxcount(b(:)%correction%area)
        abas%correction%rainfall = maxcount(b(:)%correction%rainfall)
        abas%correction%pet = maxcount(b(:)%correction%pet)

        abas%river%weight = maxcount(b(:)%river%weight)
        abas%river%area = maxcount(b(:)%river%area)
        abas%river%minimum_riverflow = maxcount(b(:)%river%minimum_riverflow)
        abas%river%concentration%time = maxcount(b(:)%river%concentration%time)
        abas%river%propagation%time = maxcount(b(:)%river%propagation%time)

        abas%thornthwaite%capacity = maxcount(b(:)%thornthwaite%capacity)

        abas%edijatno%capacity = maxcount(b(:)%edijatno%capacity)
        abas%edijatno%pet_decrease = maxcount(b(:)%edijatno%pet_decrease)

        abas%transfer%runoffseepage = maxcount(b(:)%transfer%runoffseepage)
        abas%transfer%halflife%time = maxcount(b(:)%transfer%halflife%time)
        abas%transfer%overflow%loss = maxcount(b(:)%transfer%overflow%loss)
        abas%transfer%overflow%threshold = maxcount(b(:)%transfer%overflow%threshold)
        abas%transfer%overflow%halflife%time = maxcount(b(:)%transfer%overflow%halflife%time)

        abas%gw%weight = maxcount(b(:)%gw%weight)
        abas%gw%base_level = maxcount(b(:)%gw%base_level)
        abas%gw%storage%regression = maxcount(b(:)%gw%storage%regression)
        abas%gw%storage%coefficient = maxcount(b(:)%gw%storage%coefficient)

        ! If basins have different number of gw reservoirs,
        ! "all" keeps the minimum number of gw reservoirs
        nres = self%basin_tree%ngw_reservoir
        do i = 1, self%basin_tree%ngw_reservoir
            do j = 1, self%basin_tree%nbasin
                if (i > size(b(j)%gw%res)) then
                    nres = i - 1
                    exit
                endif
            enddo
        enddo

        allocate(abas%gw%res(nres))
        allocate(ttime(self%basin_tree%nbasin))

        do i = 1, nres
            ttime = [(b(j)%gw%res(i)%halflife%tbaseflow, j = 1, size(b))]
            abas%gw%res(i)%halflife%tbaseflow = maxcount(ttime)
            ttime = [(b(j)%gw%res(i)%halflife%tdrain, j = 1, size(b))]
            abas%gw%res(i)%halflife%tdrain = maxcount(ttime)
            ttime = [(b(j)%gw%res(i)%exchanges, j = 1, size(b))]
            abas%gw%res(i)%exchanges = maxcount(ttime)
            ttime = [(b(j)%gw%res(i)%overflow%threshold, j = 1, size(b))]
            abas%gw%res(i)%overflow%threshold = maxcount(ttime)
            ttime = [(b(j)%gw%res(i)%overflow%halflife%time, j = 1, size(b))]
            abas%gw%res(i)%overflow%halflife%time = maxcount(ttime)
        enddo

        abas%snow%correction%temperature = maxcount(b(:)%snow%correction%temperature)
        abas%snow%correction%evaporation = maxcount(b(:)%snow%correction%evaporation)
        abas%snow%correction%rainfall_melting = maxcount(b(:)%snow%correction%rainfall_melting)
        abas%snow%degree_day%coefficient = maxcount(b(:)%snow%degree_day%coefficient)
        abas%snow%degree_day%temperature = maxcount(b(:)%snow%degree_day%temperature)
        abas%snow%max_retention = maxcount(b(:)%snow%max_retention)
        abas%snow%soil_melting = maxcount(b(:)%snow%soil_melting)

        abas%pumping%river%coefficient = maxcount(b(:)%pumping%river%coefficient)
        abas%pumping%river%halflife_rise%time = maxcount(b(:)%pumping%river%halflife_rise%time)
        abas%pumping%river%halflife_fall%time = maxcount(b(:)%pumping%river%halflife_fall%time)

        abas%pumping%gw%coefficient = maxcount(b(:)%pumping%gw%coefficient)
        abas%pumping%gw%halflife_rise%time = maxcount(b(:)%pumping%gw%halflife_rise%time)
        abas%pumping%gw%halflife_fall%time = maxcount(b(:)%pumping%gw%halflife_fall%time)

        end associate
    end subroutine

end module mod_basin_record