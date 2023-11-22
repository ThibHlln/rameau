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

    use mod_forecast_parameters
    use mod_forecast_correction

    use mod_maxcount
    use mod_write_value

    use mod_keywords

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

        call get_value(table, ybasin, child, stat=stat, origin=origin)
        call error_message(ybasin, 'table', stat, origin, context, error)
        if (allocated(error)) return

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
            call error_message(list(i)%key, 'table', stat, origin, context, error)
            if (allocated(error)) return
            if (list(i)%key == 'all') then
                call read_basin(context, error, input%basins, child)
                if (allocated(error)) return
            endif
        enddo

        do i = 1, size(list)
            is_basin = .false.
            call get_value(table, list(i)%key, child, stat=stat, origin=origin)
            call error_message(list(i)%key, 'table', stat, origin, context, error)
            if (allocated(error)) return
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

    subroutine read_forecast_correction(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast_correction), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        integer :: stat, origin

        real :: val

        call get_value(table, yhalflife, val, stat=stat, origin=origin)
        call error_message(yhalflife, 'real value', stat, origin, context, error)
        if (allocated(error)) return
        input(:)%halflife = val
    end subroutine

    subroutine read_forecast(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(forecast_parameters), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, yriver, child, requested=.false., stat=stat, origin=origin)
        call error_message(yriver, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_forecast_correction(context, error, input%river, child)
            if (allocated(error)) return
        end if

        call get_value(table, ygroundwater, child, requested=.false., stat=stat, origin=origin)
        call error_message(ygroundwater, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_forecast_correction(context, error, input%groundwater, child)
            if (allocated(error)) return
        end if

    end subroutine

    subroutine read_basin(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(basin), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, yforecast, child, requested=.false., stat=stat, origin=origin)
        call error_message(yforecast, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_forecast(context, error, input%forecast, child)
            if (allocated(error)) return
        end if

        call get_value(table, yriver, child, requested=.false., stat=stat, origin=origin)
        call error_message(yriver, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_river(context, error, input, child)
            if (allocated(error)) return
        end if

        ! "meteo" requested since zones and weights need to be allocated.
        call get_value(table, ymeteo, child, origin=origin)
        if (.not. associated(child)) then
            call error_message(ymeteo, 'table', 1, origin, context, error)
            if (allocated(error)) return
        end if
        call read_meteo(context, error, input, child)
        if (allocated(error)) return

        call get_value(table, ythornthwaite, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ythornthwaite, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_thornthwaite(context, error, input%thornthwaite, child)
            if (allocated(error)) return
        end if

        call get_value(table, yprogressive, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yprogressive, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_edijatno(context, error, input%edijatno, child)
            if (allocated(error)) return
        end if

        call get_value(table, ytransfer, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ytransfer, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_transfer(context, error, input%transfer, child)
            if (allocated(error)) return
        end if

        call get_value(table, ycorrection, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ycorrection, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_correction(context, error, input%correction, child)
            if (allocated(error)) return
        end if

        call get_value(table, ypumping, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ypumping, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_pumping(context, error, input%pumping, child)
            if (allocated(error)) return
        end if

        ! Requested since groundwater reservoirs need to be allocated.
        call get_value(table, ygroundwater, child, stat=stat, origin=origin)
        call error_message(ygroundwater, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call read_groundwater(context, error, input, child)
        if (allocated(error)) return

        call get_value(table, ysnow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ysnow, 'table', stat, origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, ymelting, child, requested=.false., stat=stat, origin=origin)
        call error_message(ymelting, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%soil_melting, child)
            if (allocated(error)) return
        end if

        call get_value(table, yretention, child, requested=.false., stat=stat, origin=origin)
        call error_message(yretention, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%max_retention, child)
            if (allocated(error)) return
        end if

        call get_value(table, ydegreeday, child, requested=.false., stat=stat, origin=origin)
        call error_message(ydegreeday, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_degree_day(context, error, input%degree_day, child)
            if (allocated(error)) return
        end if

        call get_value(table, ycorrection, child, requested=.false., stat=stat, origin=origin)
        call error_message(ycorrection, 'table', stat, origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, ytemperature, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ytemperature, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%temperature, child)
            if (allocated(error)) return
        end if

        call get_value(table, ypet, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ypet, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%evaporation, child)
            if (allocated(error)) return
        end if

        call get_value(table, yrainfall, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yrainfall, 'table', stat, origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, ycoefficient, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ycoefficient, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if

        call get_value(table, ytemperature, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ytemperature, 'table', stat, origin, context, error)

        if (associated(child)) then
            call read_parameter(context, error, input%temperature, child)
            if (allocated(error)) return
        end if
    end subroutine read_degree_day

    subroutine read_river(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(basin), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        integer :: i
        integer :: stat, origin
        real :: val
        type(toml_array), pointer :: array
        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == yweight) then
                call get_value(table, yweight, val, stat=stat, origin=origin)
                call error_message(yweight, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%river%weight = val
            endif
        enddo

        ! Requested = .false. since array can be unassociated
        call get_value(table, yobslim, array,&
            requested=.false., stat=stat, origin=origin)
        call error_message(yobslim, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return
        do i = 1, size(input)
            call read_obslim(context, error, input(i)%river%obslim, array)
            if (allocated(error)) return
        enddo

        call get_value(table, yarea, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yarea, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%river%area, child)
            if (allocated(error)) return
        end if

        call get_value(table, yminimum, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yminimum, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%river%minimum_riverflow, child)
            if (allocated(error)) return
        end if

        call get_value(table, yconc, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yconc, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%river%concentration%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, yprop, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yprop, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%river%propagation%time, child)
            if (allocated(error)) return
        end if
    end subroutine read_river

    subroutine read_obslim(context, error, input, array)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        real, allocatable, intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin

        if (associated(array)) then
            call get_value(array, input, stat=stat, origin=origin)
            call error_message(yobslim, 'real value', stat, origin, context, error)
            if (allocated(error)) return
        else
            if (.not. allocated(input)) then
                allocate(input(2))
                input(:) = [0.0, 0.0]
            endif
        endif
        if (size(input) /= 2) then
            call fatal_error(error, context%report( &
                "Array ", origin, " size should be 2."))
            return
        endif
    end subroutine

    subroutine read_groundwater(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(basin), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)
        type(toml_array), pointer :: array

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
            if (list(i)%key == yweight) then
                call get_value(table, yweight, val, &
                    stat=stat, origin=origin)
                call error_message(yweight, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%gw%weight = val
            endif
            if (list(i)%key == ywatertable) then
                call get_value(table, ywatertable, val_int, &
                    stat=stat, origin=origin)
                call error_message(ywatertable, 'integer value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%gw%watertable_reservoir = val_int
            endif
        enddo

        call get_value(table, yobslim, array,&
            requested=.false., stat=stat, origin=origin)
        call error_message(yobslim, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return
        do i = 1, size(input)
            call read_obslim(context, error, input(i)%gw%obslim, array)
            if (allocated(error)) return
        enddo

        call get_value(table, ystorage, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ystorage, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_storage(context, error, input%gw%storage, child)
            if (allocated(error)) return
        end if

        call get_value(table, ybaselevel, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ybaselevel, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%gw%base_level, child)
            if (allocated(error)) return
        end if

        ! Count the number of groundwater reservoir n
        do i = 1, size(list)
            read(list(i)%key, *, iostat=stat) m
            if (stat == 0) then
                n = n + 1
            endif
        enddo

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

            ! Allocate gw reservoirs
            do i = 1, size(input)
                if (.not. any(input(i)%gw%watertable_reservoir == nums(:))) then
                    write(message, "(A, A, I0, A)") &
                        ywatertable," number", &
                        input(i)%gw%watertable_reservoir, &
                        "not defined"
                    call fatal_error(error, trim(message))
                    return
                endif
                if (allocated(input(i)%gw%res)) then
                    if (size(input(i)%gw%res) < size(nums)) then
                        allocate(res_save(size(input(i)%gw%res)))
                        res_save(:) = input(i)%gw%res(:)
                        deallocate(input(i)%gw%res)
                        allocate(input(i)%gw%res(size(nums)))
                        input(i)%gw%res(:size(res_save)) = res_save
                        deallocate(res_save)
                    endif
                else
                    allocate(input(i)%gw%res(size(nums)))
                endif
            enddo
            
            do i = 1, size(nums)
                write(str, '(I0)') nums(i)
                call get_value(table, trim(str), child, requested=.false., &
                    stat=stat, origin=origin)
                call error_message(trim(str), 'table', stat, &
                    origin, context, error)
                if (allocated(error)) return
                
                if (associated(child)) then
                    do j = 1, size(input)
                        call read_groundwater_reservoir(context, error, input(j)%gw%res(i:i), child)
                        if (allocated(error)) return
                    enddo
                end if
            enddo
            deallocate(nums)
        else
            do i = 1, size(input)
                if (.not. allocated(input(i)%gw%res)) then
                    allocate(input(i)%gw%res(1))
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

        call get_value(table, ybaseflow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ybaseflow, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%halflife%tbaseflow, child)
            if (allocated(error)) return
        end if

        call get_value(table, ydrainage, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ydrainage, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%halflife%tdrain, child)
            if (allocated(error)) return
        end if

        call get_value(table, yexchanges, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yexchanges, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%exchanges, child)
            if (allocated(error)) return
        end if

        call get_value(table, yoverflow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yoverflow, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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
            if (list(i)%key == yregression) then
                call get_value(table, yregression, toggle, &
                    stat=stat, origin=origin)
                call error_message(yregression, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%regression = toggle
            endif
        enddo

        call get_value(table, ycoefficient, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ycoefficient, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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

        ! Requested = .false. since array can be unassociated
        call get_value(table, yzones, array,&
            requested=.false., stat=stat, origin=origin)
        call error_message(yzones, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return
        call read_zones(context, error, input, array)
        if (allocated(error)) return

        ! Requested = .false. since array can be unassociated
        call get_value(table, yweights, array, &
            requested=.false., stat=stat, origin=origin)
        call error_message(yweights, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return
        call read_weights(context, error, input, array)
        if (allocated(error)) return

    end subroutine read_meteo

    subroutine read_zones(context, error, input, array)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(basin), intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin
        integer :: i

        do i = 1, size(input)
            if (associated(array)) then
                call get_value(array, input(i)%meteo%zones, stat=stat, origin=origin)
                call error_message(yzones, 'integer values', stat, &
                    origin, context, error)
                if (allocated(error)) return
            endif
        enddo
    end subroutine

    subroutine read_weights(context, error, input, array)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(basin), intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin
        integer :: i

        do i = 1, size(input)
            if (associated(array)) then
                call get_value(array, input(i)%meteo%weights, stat=stat, origin=origin)
                call error_message(yweights, 'real values', stat, &
                    origin, context, error)
                if (allocated(error)) return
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

        call get_value(table, yriver, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yriver, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_pumping_river(context, error, input%river, child)
            if (allocated(error)) return
        end if

        call get_value(table, ygroundwater, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ygroundwater, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, ycoefficient, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ycoefficient, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if

        call get_value(table, yrise, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yrise, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%halflife_rise%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, yfall, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yfall, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, yarea, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yarea, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%area, child)
            if (allocated(error)) return
        end if

        call get_value(table, yrainfall, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yrainfall, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%rainfall, child)
            if (allocated(error)) return
        end if

        call get_value(table, ypet, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ypet, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, ycap, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ycap, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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
            if (list(i)%key == ypet_decrease) then
                call get_value(table, ypet_decrease, toggle, &
                    stat=stat, origin=origin)
                call error_message(ycap, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%pet_decrease = toggle
            endif
        enddo

        call get_value(table, ycap, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ycap, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, yrunsee, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yrunsee, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%runoffseepage, child)
            if (allocated(error)) return
        end if

        call get_value(table, yhalflife, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yhalflife, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%halflife%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, yoverflow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yoverflow, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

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

        call get_value(table, yhalflife, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(yhalflife, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%halflife%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, ythreshold, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(ythreshold, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call read_parameter(context, error, input%threshold, child)
            if (allocated(error)) return
        end if

        call table%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == yloss) then
                call get_value(table, yloss, loss, stat=stat, origin=origin)
                call error_message(yloss, 'string value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input%loss = loss
            endif
        enddo
    end subroutine read_overflow

    subroutine read_parameter(context, error, input, table)
        type(toml_context), intent(out) :: context
        type(error_type), allocatable, intent(out) :: error
        type(parameter), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        integer :: i
        real :: val
        logical :: val2

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == yval) then
                call get_value(table, yval, val, stat=stat, origin=origin)
                call error_message(yval, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%value = val
            endif

            if (list(i)%key == ymin) then
                call get_value(table, ymin, val, stat=stat, origin=origin)
                call error_message(ymin, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%lower  = val
            endif

            if (list(i)%key == ymax) then
                call get_value(table, ymax, val, stat=stat, origin=origin)
                call error_message(ymax, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%upper  = val
            endif

            if (list(i)%key == yopti) then
                call get_value(table, yopti, val2, stat=stat, origin=origin)
                call error_message(yopti, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%opti = val2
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

        call get_value(table, ybasin, child)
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

        integer :: i, j
        character(len=1000) :: tmp
        type(parameter), allocatable :: ttime(:)
    
        character(len=100) :: keys2(2)
        character(len=100) :: keys3(3)
        character(len=100) :: keys4(4)

        associate(b => self%basin_tree%basins)

        keys2(1) = ymeteo
        keys2(2) = yzones
        call write_value( &
            child, trim(label), keys2, &
            rbas%meteo%zones, &
            abas%meteo%zones, switch &
        )

        keys2(2) = yweights
        call write_value( &
            child, trim(label), keys2, &
            rbas%meteo%weights, &
            abas%meteo%weights, switch &
        )

        keys3(1) = yforecast
        keys3(2) = yriver
        keys3(3) = yhalflife
        call write_value( &
            child, trim(label), keys3, &
            rbas%forecast%river%halflife, &
            b(:)%forecast%river%halflife, switch &
        )

        keys3(2) = ygroundwater
        call write_value( &
            child, trim(label), keys3, &
            rbas%forecast%groundwater%halflife, &
            b(:)%forecast%groundwater%halflife, switch &
        )

        keys2(1)= ycorrection
        keys2(2)= yarea
        call write_value( &
            child, trim(label), keys2, &
            rbas%correction%area, &
            b(:)%correction%area, switch &
        )

        keys2(2)= yrainfall
        call write_value( &
            child, trim(label), keys2, &
            rbas%correction%rainfall, &
            b(:)%correction%rainfall, switch &
        )

        keys2(2)= ypet
        call write_value( &
            child, trim(label), keys2, &
            rbas%correction%pet, &
            b(:)%correction%pet, switch &
        )

        keys2(1)= yriver
        keys2(2)= yweight
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%weight, &
            b(:)%river%weight, switch &
        )

        keys2(1) = yriver
        keys2(2) = yobslim
        call write_value( &
            child, trim(label), keys2, &
            rbas%river%obslim, &
            abas%river%obslim, switch &
        )

        keys2(2)= yarea
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%area, &
            b(:)%river%area, switch &
        )

        keys2(2)= yminimum
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%minimum_riverflow, &
            b(:)%river%minimum_riverflow, switch &
        )

        keys2(2)= yconc
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%concentration%time, &
            b(:)%river%concentration%time, switch &
        )

        keys2(2)= yprop
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%propagation%time, &
            b(:)%river%propagation%time, switch &
        )

        keys2(1) = ythornthwaite
        keys2(2) = ycap
        call write_value( &
            child,  trim(label), keys2, &
            rbas%thornthwaite%capacity, &
            b(:)%thornthwaite%capacity, switch &
        )

        keys2(1) = yprogressive
        keys2(2) = ypet_decrease
        call write_value( &
            child,  trim(label), keys2, &
            rbas%edijatno%pet_decrease, &
            b(:)%edijatno%pet_decrease, switch &
        )

        keys2(2) = ycap
        call write_value( &
            child,  trim(label), keys2, &
            rbas%edijatno%capacity, &
            b(:)%edijatno%capacity, switch &
        )

        keys2(1) = ytransfer
        keys2(2) = yrunsee
        call write_value( &
            child,  trim(label), keys2, &
            rbas%transfer%runoffseepage, &
            b(:)%transfer%runoffseepage, switch &
        )

        keys2(2) = yhalflife
        call write_value( &
            child,  trim(label), keys2, &
            rbas%transfer%halflife%time, &
            b(:)%transfer%halflife%time, switch &
        )

        keys3(1) = ytransfer
        keys3(2) = yoverflow
        keys3(3) = yloss
        call write_value( &
            child,  trim(label), keys3, &
            rbas%transfer%overflow%loss, &
            b(:)%transfer%overflow%loss, switch &
        )

        keys3(3) = ythreshold
        call write_value( &
            child,  trim(label), keys3, &
            rbas%transfer%overflow%threshold, &
            b(:)%transfer%overflow%threshold, switch &
        )

        keys3(3) = yhalflife
        call write_value( &
            child,  trim(label), keys3, &
            rbas%transfer%overflow%halflife%time, &
            b(:)%transfer%overflow%halflife%time, switch &
        )

        keys2(1) = ygroundwater
        keys2(2) = yweight
        call write_value( &
            child,  trim(label), keys2, &
            rbas%gw%weight, &
            b(:)%gw%weight, switch &
        )

        keys2(1) = ygroundwater
        keys2(2) = yobslim
        call write_value( &
            child, trim(label), keys2, &
            rbas%gw%obslim, &
            abas%gw%obslim, switch &
        )

        keys2(2) = ybaselevel
        call write_value( &
            child,  trim(label), keys2, &
            rbas%gw%base_level, &
            b(:)%gw%base_level, switch &
        )

        keys2(2) = ywatertable
        call write_value( &
            child,  trim(label), keys2, &
            rbas%gw%watertable_reservoir, &
            b(:)%gw%watertable_reservoir, switch &
        )

        keys3(1) = ygroundwater
        keys3(2) = ystorage
        keys3(3) = yregression
        call write_value( &
            child,  trim(label), keys3, &
            rbas%gw%storage%regression, &
            b(:)%gw%storage%regression, switch &
        )

        keys3(3) = ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%gw%storage%coefficient, &
            b(:)%gw%storage%coefficient, switch &
        )

        allocate(ttime(self%basin_tree%nbasin))
        do i = 1, size(rbas%gw%res)
            ! b%gw%res(i) is always allocated since size(rbas%gw%res) <= size(b%gw%res)
            write(tmp, "(I0)") i
            ttime = [(b(j)%gw%res(i)%halflife%tbaseflow, j = 1, self%basin_tree%nbasin)]
            keys3(2) = trim(tmp)
            keys3(3) = ybaseflow
            call write_value( &
                child,  trim(label), keys3,&
                rbas%gw%res(i)%halflife%tbaseflow, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%halflife%tdrain, j = 1, self%basin_tree%nbasin)]
            keys3(3) = ydrainage
            call write_value( &
                child,  trim(label), keys3, &
                rbas%gw%res(i)%halflife%tdrain, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%exchanges, j = 1, self%basin_tree%nbasin)]
            keys3(3) = yexchanges
            call write_value( &
                child,  trim(label), keys3, &
                rbas%gw%res(i)%exchanges, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%overflow%threshold, j = 1, self%basin_tree%nbasin)]
            keys4(1) = ygroundwater
            keys4(2) = trim(tmp)
            keys4(3) = yoverflow
            keys4(4) = ythreshold
            call write_value( &
                child,  trim(label), keys4, &
                rbas%gw%res(i)%overflow%threshold, ttime, switch &
            )
            ttime = [(b(j)%gw%res(i)%overflow%halflife%time, j = 1, self%basin_tree%nbasin)]
            keys4(4) = yhalflife
            call write_value( &
                child,  trim(label), keys4, &
                rbas%gw%res(i)%overflow%halflife%time, ttime, switch &
            )
        enddo

        keys3(1) = ysnow
        keys3(2) = ycorrection
        keys3(3) = ytemperature
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%correction%temperature, &
            b(:)%snow%correction%temperature, switch &
        )

        keys3(3) = ypet
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%correction%evaporation, &
            b(:)%snow%correction%evaporation, switch &
        )

        keys3(3) = yrainfall
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%correction%rainfall_melting, &
            b(:)%snow%correction%rainfall_melting, switch &
        )

        keys3(2) = ydegreeday
        keys3(3) = ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%degree_day%coefficient, &
            b(:)%snow%degree_day%coefficient, switch &
        )

        keys3(2) = ydegreeday
        keys3(3) = ytemperature
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%degree_day%temperature, &
            b(:)%snow%degree_day%temperature, switch &
        )

        keys2(1) = ysnow
        keys2(2) = yretention
        call write_value( &
            child,  trim(label), keys2, &
            rbas%snow%max_retention, &
            b(:)%snow%max_retention, switch &
        )

        keys2(1) = ysnow
        keys2(2) = ymelting
        call write_value( &
            child,  trim(label), keys2, &
            rbas%snow%soil_melting, &
            b(:)%snow%soil_melting, switch &
        )

        keys3(1) = ypumping
        keys3(2) = yriver
        keys3(3) = ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%river%coefficient, &
            b(:)%pumping%river%coefficient, switch &
        )

        keys3(3) = yrise
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%river%halflife_rise%time, &
            b(:)%pumping%river%halflife_rise%time, switch &
        )

        keys3(3) = yfall
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%river%halflife_fall%time, &
            b(:)%pumping%river%halflife_fall%time, switch &
        )

        keys3(2) = ygroundwater
        keys3(3) = ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%gw%coefficient, &
            b(:)%pumping%gw%coefficient, switch &
        )

        keys3(3) = yrise
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%gw%halflife_rise%time, &
            b(:)%pumping%gw%halflife_rise%time, switch &
        )

        keys3(3) = yfall
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%gw%halflife_fall%time, &
            b(:)%pumping%gw%halflife_fall%time, switch &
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
            deallocate(values2)
            deallocate(values3)
        endif

        values(:) = 0
        do i = 1, self%basin_tree%nbasin
            if (allocated(b(i)%river%obslim)) then
                values(i) = size(b(i)%river%obslim)
            endif
        enddo
        if (.not. (any(values(:) == 0) .and. any(values(:) /= values(1)))) then
            ! Same size for all basins
            allocate(values2(self%basin_tree%nbasin, values(1)))
            allocate(values3(self%basin_tree%nbasin, values(1)))
            do i = 1, self%basin_tree%nbasin
                values2(i, :) = b(i)%river%obslim
                values3(i, :) = b(1)%river%obslim
            enddo
            if (all(values2 == values3)) then
                ! Same list for all basins
                allocate(abas%river%obslim(values(1)))
                abas%river%obslim = values2(1, :)
            endif
            deallocate(values2)
            deallocate(values3)
        endif

        values(:) = 0
        do i = 1, self%basin_tree%nbasin
            if (allocated(b(i)%gw%obslim)) then
                values(i) = size(b(i)%gw%obslim)
            endif
        enddo
        if (.not. (any(values(:) == 0) .and. any(values(:) /= values(1)))) then
            ! Same size for all basins
            allocate(values2(self%basin_tree%nbasin, values(1)))
            allocate(values3(self%basin_tree%nbasin, values(1)))
            do i = 1, self%basin_tree%nbasin
                values2(i, :) = b(i)%gw%obslim
                values3(i, :) = b(1)%gw%obslim
            enddo
            if (all(values2 == values3)) then
                ! Same list for all basins
                allocate(abas%gw%obslim(values(1)))
                abas%gw%obslim = values2(1, :)
            endif
            deallocate(values2)
            deallocate(values3)
        endif

        abas%forecast%groundwater%halflife = maxcount(b(:)%forecast%groundwater%halflife)
        abas%forecast%river%halflife = maxcount(b(:)%forecast%river%halflife)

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