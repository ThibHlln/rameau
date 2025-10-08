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
module mod_watershed_record
    use iso_fortran_env, only: stderr => error_unit, stdout => output_unit
    use serde_class, only: serde_record
    use tomlf_error, only: toml_error, make_error
    use tomlf
    use stdlib_sorting
    use datetime_module

    use mod_pumping
    use mod_influence
    use mod_thornthwaite_reservoir
    use mod_edijatno_reservoir
    use mod_transfer_reservoir
    use mod_groundwater_reservoir
    use mod_snow_reservoir
    use mod_groundwater
    use mod_watershed
    use mod_tree
    use mod_correction
    use mod_parameter
    use mod_overflow
    use mod_storage
    use mod_river
    use mod_gw_halflife
    use mod_degree_day

    use mod_forecast_correction
    use mod_forecast_parameter

    use mod_maxcount
    use mod_write_value
    use mod_arrays_all

    use mod_keywords, only : error_message

    implicit none

    private

    public :: watershed_record

    type, extends(serde_record) :: watershed_record
        type(tree) :: watershed_tree
    contains
        procedure :: load_from_toml
        procedure :: dump_to_toml
        procedure, private :: create_all_watershed
        procedure, private :: write_watershed
        procedure, private :: read_watershed
        procedure, private :: read_watersheds
        procedure, private :: read_forecast
        procedure, private :: read_forecast_parameter
        procedure, private :: read_snow
        procedure, private :: read_snow_correction
        procedure, private :: read_degree_day
        procedure, private :: read_river
        procedure, private :: read_obslim
        procedure, private :: read_storage
        procedure, private :: read_meteo
        procedure, private :: read_zones
        procedure, private :: read_weights
        procedure, private :: read_influence
        procedure, private :: read_influence_gw
        procedure, private :: read_pumping
        procedure, private :: read_pumping_river
        procedure, private :: read_correction
        procedure, private :: read_thornthwaite
        procedure, private :: read_edijatno
        procedure, private :: read_parameter
        procedure, private :: read_overflow
        procedure, private :: read_groundwater
        procedure, private :: read_transfer
        procedure, private :: read_groundwater_reservoir
    end type watershed_record

contains

    subroutine load_from_toml(self, table, context, error)
        class(watershed_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%ywatershed, child, stat=stat, origin=origin)
        call error_message(self%kw%ywatershed, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call self%read_watersheds(context, error, self%watershed_tree, child)
        if (allocated(error)) return

    end subroutine load_from_toml

    subroutine read_watersheds(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(tree), intent(inout) :: input
        type(toml_table), intent(inout) :: table

        type(toml_key), allocatable :: list(:)
        type(toml_table), pointer :: child

        integer :: stat, origin
        integer :: i
        integer :: ipos
        logical :: is_watershed


        call table%get_keys(list)

        ! Read 'all'
        do i = 1, size(list)
            call get_value(table, list(i)%key, child, stat=stat, origin=origin)
            call error_message(list(i)%key, 'table', stat, origin, context, error)
            if (allocated(error)) return
            if (list(i)%key == 'all') then
                call self%read_watershed(context, error, input%watersheds, child)
                if (allocated(error)) return
            endif
        enddo

        ! Read each watershed
        do i = 1, size(list)
            is_watershed = .false.
            call get_value(table, list(i)%key, child, stat=stat, origin=origin)
            call error_message(list(i)%key, 'table', stat, origin, context, error)
            if (allocated(error)) return
            if (list(i)%key /= 'all') then
                call watershed_exists(input, list(i)%key, is_watershed, ipos)
                if (is_watershed) then
                    call self%read_watershed(context, error, input%watersheds(ipos:ipos), child)
                    if (allocated(error)) return
                else
                    write(stdout, *) "Warning: watershed ", list(i)%key, " not defined in watersheds tree."
                endif
            endif
        enddo
    end subroutine read_watersheds

    subroutine watershed_exists(watershed_tree, str, is_watershed, num)
        type(tree), intent(inout) :: watershed_tree

        character(len=*), intent(in) :: str
        logical, intent(out) :: is_watershed
        integer, intent(out) :: num

        integer :: ierr
        logical, allocatable :: mask(:)

        allocate(mask(watershed_tree%nwatershed))

        read(str, *, iostat=ierr) num

        is_watershed = .false.

        if (ierr == 0) then
            mask = num == watershed_tree%watersheds(:)%id_watershed
            is_watershed = any(mask)
            if (is_watershed) then
                num = findloc(watershed_tree%watersheds(:)%id_watershed, num, dim=1)
            endif
        endif

        deallocate(mask)
    end subroutine watershed_exists

    subroutine read_watershed(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(watershed), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        character(len=:), allocatable :: name
        character(len=30) :: buffer

        integer :: stat, origin
        integer :: i
        logical :: b

        call get_value(table, self%kw%yname, name, "", stat=stat, origin=origin)
        call error_message(self%kw%yname, 'string value', stat, origin, context, error)
        if (allocated(error)) return
        do i = 1, size(input)
            if (trim(name) == "") then
                write(buffer, '("Watershed", X, I0)') input(i)%id_watershed
                input(i)%name = trim(buffer)
            else
                input(i)%name = name
            endif
        enddo

        call get_value(table, self%kw%yis_confluence, b, .false., stat=stat, origin=origin)
        call error_message(self%kw%yis_confluence, 'boolean value', stat, origin, context, error)
        if (allocated(error)) return
        do i = 1, size(input)
            input(i)%is_confluence = b
        enddo

        call get_value(table, self%kw%yunit_tstep, b, .false., stat=stat, origin=origin)
        call error_message(self%kw%yunit_tstep, 'boolean value', stat, origin, context, error)
        if (allocated(error)) return
        do i = 1, size(input)
            input(i)%unit_time_step = b
        enddo

        call get_value(table, self%kw%yforecast, child, stat=stat, origin=origin, requested=.false.)
        call error_message(self%kw%yforecast, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_forecast(context, error, input%forecast, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yriver, child, requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yriver, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_river(context, error, input, child)
            if (allocated(error)) return
        endif

        ! "meteo" requested since zones and weights need to be allocated.
        call get_value(table, self%kw%ymeteo, child, stat=stat, origin=origin)
        call error_message(self%kw%ymeteo, 'table', stat, origin, context, error)
        if (allocated(error)) return

        call self%read_meteo(context, error, input, child)
        if (allocated(error)) return

        call get_value(table, self%kw%ythornthwaite, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ythornthwaite, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_thornthwaite(context, error, input%thornthwaite, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yprogressive, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yprogressive, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_edijatno(context, error, input%edijatno, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ytransfer, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ytransfer, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_transfer(context, error, input%transfer, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ycorrection, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ycorrection, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_correction(context, error, input%correction, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yinfluence, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yinfluence, 'table', stat, origin, &
            context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_influence(context, error, input%influences, child)
            if (allocated(error)) return
        endif

        call get_value(table, self%kw%ypumping, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ypumping, 'table', stat, origin, &
            context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_pumping(context, error, input%pumping, child)
            if (allocated(error)) return
        end if

        ! Requested = .true. since read_groundwater needs to be 
        ! done for initializing groundwater reservoir size.
        call get_value(table, self%kw%ygroundwater, child, &
            stat=stat, origin=origin)
        call error_message(self%kw%ygroundwater, 'table', &
            stat, origin, context, error)
        if (allocated(error)) return

        call self%read_groundwater(context, error, input, child)
        if (allocated(error)) return

        call get_value(table, self%kw%ysnow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ysnow, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_snow(context, error, input%snow, child)
            if (allocated(error)) return
        end if
    end subroutine read_watershed

    subroutine read_forecast(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(forecast_correction), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%yriver, child, stat=stat, origin=origin, requested=.false.)
        call error_message(self%kw%yriver, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_forecast_parameter(context, error, input%river, child)
            if (allocated(error)) return
        endif

        call get_value(table, self%kw%ygroundwater, child, stat=stat, origin=origin, requested=.false.)
        call error_message(self%kw%ygroundwater, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_forecast_parameter(context, error, input%groundwater, child)
            if (allocated(error)) return
        endif
    end subroutine

    subroutine read_forecast_parameter(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(forecast_parameter), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_key), allocatable :: list(:)
        integer :: stat, origin

        integer :: i
        real :: val
        logical :: val_bool

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == self%kw%yhalflife) then
                call get_value(table, self%kw%yhalflife, val, &
                    stat=stat, origin=origin)
                call error_message(self%kw%ypet_decrease, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%halflife = val
            endif
            if (list(i)%key == self%kw%yhalflife_estimation) then
                call get_value(table, self%kw%yhalflife_estimation, val_bool, &
                    stat=stat, origin=origin)
                call error_message(self%kw%yhalflife_estimation, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%halflife_estimation = val_bool
            endif
        enddo

    end subroutine

    subroutine read_snow(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(snow_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%ymelting, child, requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%ymelting, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%soil_melting, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yretention, child, requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yretention, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%max_retention, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ydegreeday, child, requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%ydegreeday, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_degree_day(context, error, input%degree_day, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ycorrection, child, requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%ycorrection, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_snow_correction(context, error, input%correction, child)
            if (allocated(error)) return
        end if
    end subroutine read_snow

    subroutine read_snow_correction(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(snow_correction), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%ytemperature, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ytemperature, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%temperature, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ypet, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ypet, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%evaporation, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yrainfall, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yrainfall, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%rainfall_melting, child)
            if (allocated(error)) return
        end if
    end subroutine

    subroutine read_degree_day(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(degree_day), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%ycoefficient, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ycoefficient, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ytemperature, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ytemperature, 'table', stat, origin, context, error)

        if (associated(child)) then
            call self%read_parameter(context, error, input%temperature, child)
            if (allocated(error)) return
        end if
    end subroutine read_degree_day

    subroutine read_river(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(watershed), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        integer :: i
        integer :: stat, origin
        real :: val
        type(toml_array), pointer :: array
        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == self%kw%yweight) then
                call get_value(table, self%kw%yweight, val, stat=stat, origin=origin)
                call error_message(self%kw%yweight, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%river%weight = val
            endif
        enddo

        ! Requested = .false. since array can be unassociated
        call get_value(table, self%kw%yobslim, array, &
            requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yobslim, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(array)) then
            do i = 1, size(input)
                call self%read_obslim(context, error, input(i)%river%obslim, array)
                if (allocated(error)) return
            enddo
        endif

        call get_value(table, self%kw%yarea, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yarea, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%river%area, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yminimum, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yminimum, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%river%exchange_riverflow, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yconc, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yconc, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%river%concentration%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yprop, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yprop, 'table', stat, origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%river%propagation%time, child)
            if (allocated(error)) return
        end if
    end subroutine read_river

    subroutine read_obslim(self, context, error, input, array)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        real, allocatable, intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin

        call get_value(array, input, stat=stat, origin=origin)
        call error_message(self%kw%yobslim, 'real value', stat, origin, context, error)
        if (allocated(error)) return
        if (size(input) /= 2) then
            call make_error(error, context%report( &
                "Array ", origin, " size should be 2."))
            return
        endif
    end subroutine

    subroutine read_groundwater(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(watershed), intent(inout) :: input(:)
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
        logical :: val_bool
        character(len=1024) :: message
        integer, allocatable :: nums(:)
        character(len=1000) :: str
        type(groundwater_reservoir), allocatable :: res_save(:)

        n = 0
        m = 0

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == self%kw%yweight) then
                call get_value(table, self%kw%yweight, val, &
                    stat=stat, origin=origin)
                call error_message(self%kw%yweight, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input%gw%weight = val
            endif
            if (list(i)%key == self%kw%ywatertable) then
                call get_value(table, self%kw%ywatertable, val_int, &
                    stat=stat, origin=origin)
                call error_message(self%kw%ywatertable, 'integer value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input%gw%observed_reservoir = val_int
            endif
            if (list(i)%key == self%kw%ydirect_pumping) then
                call get_value(table, self%kw%ydirect_pumping, val_bool, &
                    stat=stat, origin=origin)
                call error_message(self%kw%ydirect_pumping, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input%gw%direct_pumping = val_bool
            endif
        enddo

        call get_value(table, self%kw%yobslim, array,&
            requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yobslim, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(array)) then
            do i = 1, size(input)
                call self%read_obslim(context, error, input(i)%gw%obslim, array)
                if (allocated(error)) return
            enddo
        endif

        call get_value(table, self%kw%ystorage, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ystorage, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_storage(context, error, input%gw%storage, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ybaselevel, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ybaselevel, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%gw%base_level, child)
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
                    call make_error(error, &
                        "Error in the numeration of groundwater reservoirs")
                    return
                endif
            enddo

            ! Allocate gw reservoirs
            do i = 1, size(input)
                if (.not. any(input(i)%gw%observed_reservoir == nums(:))) then
                    write(message, "(A, A, I0, A)") &
                        self%kw%ywatertable," number", &
                        input(i)%gw%observed_reservoir, &
                        "not defined"
                    call make_error(error, trim(message))
                    return
                endif
                if (allocated(input(i)%gw%res)) then
                    if (size(input(i)%gw%res) < size(nums)) then
                        allocate(res_save(size(input(i)%gw%res)))
                        res_save = input(i)%gw%res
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
                        call self%read_groundwater_reservoir( &
                            context, error, input(j)%gw%res(i:i), child &
                        )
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

    subroutine read_groundwater_reservoir(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(groundwater_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table
        integer :: stat, origin

        type(toml_table), pointer :: child

        call get_value(table, self%kw%ybaseflow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ybaseflow, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%halflife%tbaseflow, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ydrainage, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ydrainage, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%halflife%tdrain, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yexchanges, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yexchanges, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%exchanges, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yoverflow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yoverflow, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_overflow(context, error, input%overflow, child)
            if (allocated(error)) return
        end if
    end subroutine read_groundwater_reservoir

    subroutine read_storage(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(storage), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        integer :: i
        logical :: toggle

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == self%kw%yregression) then
                call get_value(table, self%kw%yregression, toggle, &
                    stat=stat, origin=origin)
                call error_message(self%kw%yregression, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%regression = toggle
            endif
        enddo

        call get_value(table, self%kw%ycoefficient, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ycoefficient, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if
    end subroutine read_storage

    subroutine read_meteo(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(watershed), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_array), pointer :: array

        integer :: stat, origin
        integer :: i

        ! Requested = .false. since array can be unassociated
        call get_value(table, self%kw%yzones, array,&
            requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yzones, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return
        
        if (associated(array)) then
            do i = 1, size(input)
                call self%read_zones(context, error, input(i)%meteo%zones, array)
                if (allocated(error)) return
            enddo
        endif

        ! Requested = .false. since array can be unassociated
        call get_value(table, self%kw%yweights, array, &
            requested=.false., stat=stat, origin=origin)
        call error_message(self%kw%yweights, 'array', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(array)) then
            do i = 1, size(input)
                call self%read_weights(context, error, input(i)%meteo%weights, array)
                if (allocated(error)) return
            enddo
        endif

    end subroutine read_meteo

    subroutine read_zones(self, context, error, input, array)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        integer, allocatable, intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin

        call get_value(array, input, stat=stat, origin=origin)
        call error_message(self%kw%yzones, 'integer values', stat, &
            origin, context, error)
        if (allocated(error)) return
    end subroutine

    subroutine read_weights(self, context, error, input, array)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        real, allocatable, intent(inout) :: input(:)
        type(toml_array), pointer, intent(inout) :: array

        integer :: stat, origin

        call get_value(array, input, stat=stat, origin=origin)
        call error_message(self%kw%yweights, 'real values', stat, &
            origin, context, error)
        if (allocated(error)) return
    end subroutine read_weights

    subroutine read_influence(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(influence), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        integer :: stat, origin

        call get_value(table, self%kw%ygroundwater, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ygroundwater, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_influence_gw(context, error, input, child)
            if (allocated(error)) return
        endif
    end subroutine

    subroutine read_influence_gw(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(influence), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)
        integer :: stat, origin
        integer :: n, m
        integer :: i, j

        integer, allocatable :: nums(:)
        character(len=1000) :: str
        type(pumping_reservoir), allocatable :: res_save(:)

        call table%get_keys(list)

        n = 0
        m = 0

        ! Count the number of influences
        do i = 1, size(list)
            read(list(i)%key, *, iostat=stat) m
            if (stat == 0) then
                n = n + 1
            endif
        enddo

        ! If influences
        if (n > 0) then
            allocate(nums(n))
            n = 0
            do i = 1, size(list)
                read(list(i)%key, *, iostat=stat) m
                if (stat == 0) then
                    n = n + 1
                    nums(n) = m
                endif
            enddo

            ! size(nums) = number of influences
            call ord_sort(nums)
            do i = 1, size(nums)
                if (i /= nums(i)) then
                    call make_error(error, &
                        "Error in the numeration of influences")
                    return
                endif
            enddo

            ! Allocate GW influences
            do i = 1, size(input)
                if (allocated(input(i)%gw)) then
                    if (size(input(i)%gw) < size(nums)) then
                        allocate(res_save(size(input(i)%gw)))
                        res_save = input(i)%gw
                        deallocate(input(i)%gw)
                        allocate(input(i)%gw(size(nums)))
                        input(i)%gw(:size(res_save)) = res_save
                        deallocate(res_save)
                    endif
                else
                    allocate(input(i)%gw(size(nums)))
                endif
            enddo

            ! Read parameters
            do i = 1, size(nums)
                write(str, '(I0)') nums(i)
                call get_value(table, trim(str), child, requested=.false., &
                    stat=stat, origin=origin)
                call error_message(trim(str), 'table', stat, &
                    origin, context, error)
                if (allocated(error)) return
                
                if (associated(child)) then
                    do j = 1, size(input)
                        call self%read_pumping_river( &
                            context, error, input(j)%gw(i:i), child &
                        )
                        if (allocated(error)) return
                    enddo
                end if
            enddo
        endif
    end subroutine

    subroutine read_pumping(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(pumping), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%yriver, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yriver, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_pumping_river(context, error, input%river, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ygroundwater, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ygroundwater, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_pumping_river(context, error, input%gw, child)
            if (allocated(error)) return
        end if
    end subroutine read_pumping


    subroutine read_pumping_river(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(pumping_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%ycoefficient, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ycoefficient, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%coefficient, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yrise, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yrise, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%halflife_rise%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yfall, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yfall, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%halflife_fall%time, child)
            if (allocated(error)) return
        end if

    end subroutine read_pumping_river

    subroutine read_correction(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(correction), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%yarea, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yarea, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%area, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yrainfall, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yrainfall, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%rainfall, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ypet, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ypet, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%pet, child)
            if (allocated(error)) return
        end if
    end subroutine read_correction

    subroutine read_thornthwaite(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(thornthwaite_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%ycap, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ycap, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%capacity, child)
            if (allocated(error)) return
        end if
    end subroutine read_thornthwaite

    subroutine read_edijatno(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(edijatno_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        logical :: toggle
        integer :: i

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == self%kw%ypet_decrease) then
                call get_value(table, self%kw%ypet_decrease, toggle, &
                    stat=stat, origin=origin)
                call error_message(self%kw%ypet_decrease, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%pet_decrease = toggle
            endif
        enddo

        call get_value(table, self%kw%ycap, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ycap, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%capacity, child)
            if (allocated(error)) return
        end if
    end subroutine read_edijatno

    subroutine read_transfer(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(transfer_reservoir), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child

        integer :: stat, origin

        call get_value(table, self%kw%yrunsee, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yrunsee, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%runoffseepage, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yhalflife, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yhalflife, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%halflife%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%yoverflow, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yoverflow, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_overflow(context, error, input%overflow, child)
            if (allocated(error)) return
        end if
    end subroutine read_transfer

    subroutine read_overflow(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(overflow), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        integer :: i
        integer :: stat, origin
        character(len=:), allocatable :: loss

        call get_value(table, self%kw%yhalflife, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%yhalflife, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%halflife%time, child)
            if (allocated(error)) return
        end if

        call get_value(table, self%kw%ythreshold, child, requested=.false., &
            stat=stat, origin=origin)
        call error_message(self%kw%ythreshold, 'table', stat, &
            origin, context, error)
        if (allocated(error)) return

        if (associated(child)) then
            call self%read_parameter(context, error, input%threshold, child)
            if (allocated(error)) return
        end if

        call table%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == self%kw%yloss) then
                call get_value(table, self%kw%yloss, loss, stat=stat, origin=origin)
                call error_message(self%kw%yloss, 'string value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input%loss = loss
            endif
        enddo
    end subroutine read_overflow

    subroutine read_parameter(self, context, error, input, table)
        class(watershed_record), intent(inout) :: self
        type(toml_context), intent(out) :: context
        type(toml_error), allocatable, intent(out) :: error
        type(parameter), intent(inout) :: input(:)
        type(toml_table), intent(inout) :: table

        type(toml_key), allocatable :: list(:)

        integer :: stat, origin
        integer :: i
        real :: val
        logical :: val2
        integer :: val_int

        call table%get_keys(list)

        do i = 1, size(list)
            if (list(i)%key == self%kw%yval) then
                call get_value(table, self%kw%yval, val, stat=stat, origin=origin)
                call error_message(self%kw%yval, 'real value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%value = val
            endif

            if (list(i)%key == self%kw%yopti) then
                call get_value(table, self%kw%yopti, val2, stat=stat, origin=origin)
                call error_message(self%kw%yopti, 'boolean value', stat, &
                    origin, context, error)
                if (allocated(error)) return
                input(:)%opti = val2
            endif
            
            if (input(1)%bounds) then
                if (list(i)%key == self%kw%ymin) then
                    call get_value(table, self%kw%ymin, val, stat=stat, origin=origin)
                    call error_message(self%kw%ymin, 'real value', stat, &
                        origin, context, error)
                    if (allocated(error)) return
                    input(:)%lower  = val
                endif

                if (list(i)%key == self%kw%ymax) then
                    call get_value(table, self%kw%ymax, val, stat=stat, origin=origin)
                    call error_message(self%kw%ymax, 'real value', stat, &
                        origin, context, error)
                    if (allocated(error)) return
                    input(:)%upper  = val
                endif

                if (list(i)%key == self%kw%ysameas) then
                    call get_value(table, self%kw%ysameas, val_int, stat=stat, origin=origin)
                    call error_message(self%kw%ysameas, 'integer value', stat, &
                        origin, context, error)
                    if (allocated(error)) return
                    input(:)%sameas = val_int
                endif
            endif
        enddo

    end subroutine read_parameter

    subroutine dump_to_toml(self, table, error)
        class(watershed_record), intent(inout) :: self
        type(toml_table), intent(inout) :: table
        type(toml_error), allocatable, intent(out) :: error

        type(toml_table), pointer :: child

        integer :: i
        character(len=1000) :: label
        type(watershed) :: abas

        call get_value(table, self%kw%ywatershed, child)
        child%implicit = .true.

        call self%create_all_watershed(abas)

        call self%write_watershed(child, abas, abas, self%kw%yall, .true.)
    
        do i = 1, self%watershed_tree%nwatershed
            write(label, "(I0)") self%watershed_tree%watersheds(i)%iwatershed
            call self%write_watershed( &
                child, abas, self%watershed_tree%watersheds(i), &
                trim(label), .false. &
            )
        enddo
    end subroutine dump_to_toml

    subroutine write_watershed(self, child, abas, rbas, label, switch)
        class(watershed_record), intent(inout) :: self
        type(toml_table), intent(inout) :: child
        type(watershed), intent(in) :: abas
        type(watershed), intent(in) :: rbas
        character(len=*), intent(in) :: label
        logical, intent(in) :: switch

        integer :: i, j
        character(len=1000) :: tmp
        type(parameter), allocatable :: ttime(:, :)
        character(len=2048), allocatable :: names(:)
    
        character(len=100) :: keys1(1)
        character(len=100) :: keys2(2)
        character(len=100) :: keys3(3)
        character(len=100) :: keys4(4)

        associate(b => self%watershed_tree%watersheds)

        allocate(names(self%watershed_tree%nwatershed))

        keys1(1) = self%kw%yname
        do j = 1, self%watershed_tree%nwatershed
            names(j) = b(j)%name
        enddo
        call write_value( &
            child, trim(label), keys1,&
            rbas%name, names, switch &
        )

        keys1(1) = self%kw%yis_confluence
        call write_value( &
            child,  trim(label), keys1, &
            rbas%is_confluence, &
            b%is_confluence, switch &
        )

        keys1(1) = self%kw%yunit_tstep
        call write_value( &
            child,  trim(label), keys1, &
            rbas%unit_time_step, &
            b%unit_time_step, switch &
        )

        keys2(1) = self%kw%ymeteo
        keys2(2) = self%kw%yzones
        if (allocated(rbas%meteo%zones)) then
            call write_value( &
                child, trim(label), keys2, &
                rbas%meteo%zones, &
                abas%meteo%zones, switch &
            )
        endif

        keys2(2) = self%kw%yweights
        if (allocated(rbas%meteo%weights)) then
            call write_value( &
                child, trim(label), keys2, &
                rbas%meteo%weights, &
                abas%meteo%weights, switch &
            )
        endif

        keys3(1) = self%kw%yforecast
        keys3(2) = self%kw%yriver
        keys3(3) = self%kw%yhalflife
        call write_value( &
            child, trim(label), keys3, &
            rbas%forecast%river%halflife, &
            b%forecast%river%halflife, switch &
        )

        keys3(3) = self%kw%yhalflife_estimation
        call write_value( &
            child, trim(label), keys3, &
            rbas%forecast%river%halflife_estimation, &
            b%forecast%river%halflife_estimation, switch &
        )

        keys3(2) = self%kw%ygroundwater
        keys3(3) = self%kw%yhalflife
        call write_value( &
            child, trim(label), keys3, &
            rbas%forecast%groundwater%halflife, &
            b%forecast%groundwater%halflife, switch &
        )

        keys3(3) = self%kw%yhalflife_estimation
        call write_value( &
            child, trim(label), keys3, &
            rbas%forecast%groundwater%halflife_estimation, &
            b%forecast%groundwater%halflife_estimation, switch &
        )

        keys2(1)= self%kw%ycorrection
        keys2(2)= self%kw%yarea
        call write_value( &
            child, trim(label), keys2, &
            rbas%correction%area, &
            b%correction%area, switch &
        )

        keys2(2)= self%kw%yrainfall
        call write_value( &
            child, trim(label), keys2, &
            rbas%correction%rainfall, &
            b%correction%rainfall, switch &
        )

        keys2(2)= self%kw%ypet
        call write_value( &
            child, trim(label), keys2, &
            rbas%correction%pet, &
            b%correction%pet, switch &
        )

        keys2(1)= self%kw%yriver
        keys2(2)= self%kw%yweight
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%weight, &
            b%river%weight, switch &
        )

        keys2(1) = self%kw%yriver
        keys2(2) = self%kw%yobslim
        if (allocated(rbas%river%obslim)) then
            call write_value( &
                child, trim(label), keys2, &
                rbas%river%obslim, &
                abas%river%obslim, switch &
            )
        endif

        keys2(2)= self%kw%yarea
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%area, &
            b%river%area, switch &
        )

        keys2(2)= self%kw%yminimum
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%exchange_riverflow, &
            b%river%exchange_riverflow, switch &
        )

        keys2(2)= self%kw%yconc
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%concentration%time, &
            b%river%concentration%time, switch &
        )

        keys2(2)= self%kw%yprop
        call write_value( &
            child,  trim(label), keys2, &
            rbas%river%propagation%time, &
            b%river%propagation%time, switch &
        )

        keys2(1) = self%kw%ythornthwaite
        keys2(2) = self%kw%ycap
        call write_value( &
            child,  trim(label), keys2, &
            rbas%thornthwaite%capacity, &
            b%thornthwaite%capacity, switch &
        )

        keys2(1) = self%kw%yprogressive
        keys2(2) = self%kw%ypet_decrease
        call write_value( &
            child,  trim(label), keys2, &
            rbas%edijatno%pet_decrease, &
            b%edijatno%pet_decrease, switch &
        )

        keys2(2) = self%kw%ycap
        call write_value( &
            child,  trim(label), keys2, &
            rbas%edijatno%capacity, &
            b%edijatno%capacity, switch &
        )

        keys2(1) = self%kw%ytransfer
        keys2(2) = self%kw%yrunsee
        call write_value( &
            child,  trim(label), keys2, &
            rbas%transfer%runoffseepage, &
            b%transfer%runoffseepage, switch &
        )

        keys2(2) = self%kw%yhalflife
        call write_value( &
            child,  trim(label), keys2, &
            rbas%transfer%halflife%time, &
            b%transfer%halflife%time, switch &
        )

        keys3(1) = self%kw%ytransfer
        keys3(2) = self%kw%yoverflow
        keys3(3) = self%kw%yloss
        call write_value( &
            child,  trim(label), keys3, &
            rbas%transfer%overflow%loss, &
            b%transfer%overflow%loss, switch &
        )

        keys3(3) = self%kw%ythreshold
        call write_value( &
            child,  trim(label), keys3, &
            rbas%transfer%overflow%threshold, &
            b%transfer%overflow%threshold, switch &
        )

        keys3(3) = self%kw%yhalflife
        call write_value( &
            child,  trim(label), keys3, &
            rbas%transfer%overflow%halflife%time, &
            b%transfer%overflow%halflife%time, switch &
        )

        keys2(1) = self%kw%ygroundwater
        keys2(2) = self%kw%yweight
        call write_value( &
            child,  trim(label), keys2, &
            rbas%gw%weight, &
            b%gw%weight, switch &
        )

        keys2(1) = self%kw%ygroundwater
        keys2(2) = self%kw%yobslim
        if (allocated(rbas%gw%obslim)) then
            call write_value( &
                child, trim(label), keys2, &
                rbas%gw%obslim, &
                abas%gw%obslim, switch &
            )
        endif

        keys2(2) = self%kw%ybaselevel
        call write_value( &
            child,  trim(label), keys2, &
            rbas%gw%base_level, &
            b%gw%base_level, switch &
        )

        keys2(2) = self%kw%ywatertable
        call write_value( &
            child,  trim(label), keys2, &
            rbas%gw%observed_reservoir, &
            b%gw%observed_reservoir, switch &
        )

        keys2(2) = self%kw%ydirect_pumping
        call write_value( &
            child,  trim(label), keys2, &
            rbas%gw%direct_pumping, &
            b%gw%direct_pumping, switch &
        )

        keys3(1) = self%kw%ygroundwater
        keys3(2) = self%kw%ystorage
        keys3(3) = self%kw%yregression
        call write_value( &
            child,  trim(label), keys3, &
            rbas%gw%storage%regression, &
            b%gw%storage%regression, switch &
        )

        keys3(3) = self%kw%ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%gw%storage%coefficient, &
            b%gw%storage%coefficient, switch &
        )

        allocate(ttime(5, self%watershed_tree%nwatershed))
        do i = 1, size(rbas%gw%res)
            ! b%gw%res(i) is always allocated since size(rbas%gw%res) <= size(b%gw%res)
            write(tmp, "(I0)") i
            do j = 1, self%watershed_tree%nwatershed
                ttime(1, j) = b(j)%gw%res(i)%halflife%tbaseflow
                ttime(2, j) = b(j)%gw%res(i)%halflife%tdrain
                ttime(3, j) = b(j)%gw%res(i)%exchanges
                ttime(4, j) = b(j)%gw%res(i)%overflow%threshold
                ttime(5, j) = b(j)%gw%res(i)%overflow%halflife%time
            enddo
            keys3(2) = trim(tmp)
            keys3(3) = self%kw%ybaseflow
            call write_value( &
                child,  trim(label), keys3,&
                rbas%gw%res(i)%halflife%tbaseflow, ttime(1, :), switch &
            )
            keys3(3) = self%kw%ydrainage
            call write_value( &
                child,  trim(label), keys3, &
                rbas%gw%res(i)%halflife%tdrain, ttime(2, :), switch &
            )
            keys3(3) = self%kw%yexchanges
            call write_value( &
                child,  trim(label), keys3, &
                rbas%gw%res(i)%exchanges, ttime(3, :), switch &
            )
            keys4(1) = self%kw%ygroundwater
            keys4(2) = trim(tmp)
            keys4(3) = self%kw%yoverflow
            keys4(4) = self%kw%ythreshold
            call write_value( &
                child,  trim(label), keys4, &
                rbas%gw%res(i)%overflow%threshold, ttime(4, :), switch &
            )
            keys4(4) = self%kw%yhalflife
            call write_value( &
                child,  trim(label), keys4, &
                rbas%gw%res(i)%overflow%halflife%time, ttime(5, :), switch &
            )
        enddo

        keys3(1) = self%kw%ysnow
        keys3(2) = self%kw%ycorrection
        keys3(3) = self%kw%ytemperature
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%correction%temperature, &
            b%snow%correction%temperature, switch &
        )

        keys3(3) = self%kw%ypet
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%correction%evaporation, &
            b%snow%correction%evaporation, switch &
        )

        keys3(3) = self%kw%yrainfall
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%correction%rainfall_melting, &
            b%snow%correction%rainfall_melting, switch &
        )

        keys3(2) = self%kw%ydegreeday
        keys3(3) = self%kw%ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%degree_day%coefficient, &
            b%snow%degree_day%coefficient, switch &
        )

        keys3(2) = self%kw%ydegreeday
        keys3(3) = self%kw%ytemperature
        call write_value( &
            child,  trim(label), keys3, &
            rbas%snow%degree_day%temperature, &
            b%snow%degree_day%temperature, switch &
        )

        keys2(1) = self%kw%ysnow
        keys2(2) = self%kw%yretention
        call write_value( &
            child,  trim(label), keys2, &
            rbas%snow%max_retention, &
            b%snow%max_retention, switch &
        )

        keys2(1) = self%kw%ysnow
        keys2(2) = self%kw%ymelting
        call write_value( &
            child,  trim(label), keys2, &
            rbas%snow%soil_melting, &
            b%snow%soil_melting, switch &
        )

        keys3(1) = self%kw%ypumping
        keys3(2) = self%kw%yriver
        keys3(3) = self%kw%ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%river%coefficient, &
            b%pumping%river%coefficient, switch &
        )

        keys3(3) = self%kw%yrise
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%river%halflife_rise%time, &
            b%pumping%river%halflife_rise%time, switch &
        )

        keys3(3) = self%kw%yfall
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%river%halflife_fall%time, &
            b%pumping%river%halflife_fall%time, switch &
        )

        keys3(2) = self%kw%ygroundwater
        keys3(3) = self%kw%ycoefficient
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%gw%coefficient, &
            b%pumping%gw%coefficient, switch &
        )

        keys3(3) = self%kw%yrise
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%gw%halflife_rise%time, &
            b%pumping%gw%halflife_rise%time, switch &
        )

        keys3(3) = self%kw%yfall
        call write_value( &
            child,  trim(label), keys3, &
            rbas%pumping%gw%halflife_fall%time, &
            b%pumping%gw%halflife_fall%time, switch &
        )

        keys4(1) = self%kw%yinfluence
        keys4(2) = self%kw%ygroundwater
        if (allocated(rbas%influences%gw)) then
            if (allocated(ttime)) deallocate(ttime)
            allocate(ttime(3, self%watershed_tree%nwatershed))
            do i = 1, size(rbas%influences%gw)
                write(tmp, "(I0)") i
                do j = 1, self%watershed_tree%nwatershed
                    if (allocated(b(j)%influences%gw)) then
                        ttime(1, j) = b(j)%influences%gw(i)%coefficient
                        ttime(2, j) = b(j)%influences%gw(i)%halflife_rise%time
                        ttime(3, j) = b(j)%influences%gw(i)%halflife_fall%time
                    else
                        ttime(:, j) = Parameter()
                    endif
                enddo
                keys4(3) = trim(tmp)
                keys4(4) = self%kw%ycoefficient
                call write_value( &
                    child,  trim(label), keys4,&
                    rbas%influences%gw(i)%coefficient, ttime(1, :), switch &
                )

                keys4(4) = self%kw%yrise
                call write_value( &
                    child,  trim(label), keys4,&
                    rbas%influences%gw(i)%halflife_rise%time, &
                    ttime(2, :), switch &
                )
                keys4(4) = self%kw%yfall
                call write_value( &
                    child,  trim(label), keys4,&
                    rbas%influences%gw(i)%halflife_fall%time, &
                    ttime(3, :), switch &
                )
            enddo
        endif
        end associate
    end subroutine write_watershed

    subroutine create_all_watershed(self, abas)
        class(watershed_record), intent(inout) :: self
        type(watershed), intent(out) :: abas

        integer :: i, j
        integer :: nres

        type(parameter), allocatable :: ttime(:, :)

        type(real_wrap_field), allocatable :: rfields(:)
        type(int_wrap_field), allocatable :: ifields(:)

        character(len=2048), allocatable :: names(:)
    
        allocate(names(self%watershed_tree%nwatershed))

        associate(b => self%watershed_tree%watersheds)

        do j = 1, self%watershed_tree%nwatershed
            names(j) = b(j)%name
        enddo
        abas%name = trim(maxcount(names))

        allocate(rfields(self%watershed_tree%nwatershed))
        allocate(ifields(self%watershed_tree%nwatershed))

        do i = 1, self%watershed_tree%nwatershed
            if (allocated(ifields(i)%field)) deallocate(ifields(i)%field)
            if (allocated(b(i)%meteo%zones)) then
                allocate(ifields(i)%field(size(b(i)%meteo%zones)))
                ifields(i)%field = b(i)%meteo%zones
            endif
        enddo
        call create_arrays(self%watershed_tree%nwatershed, ifields, abas%meteo%zones)

        do i = 1, self%watershed_tree%nwatershed
            if (allocated(rfields(i)%field)) deallocate(rfields(i)%field)
            if (allocated(b(i)%meteo%weights)) then
                allocate(rfields(i)%field(size(b(i)%meteo%weights)))
                rfields(i)%field = b(i)%meteo%weights
            endif
        enddo
        call create_arrays(self%watershed_tree%nwatershed, rfields, abas%meteo%weights)


        do i = 1, self%watershed_tree%nwatershed
            if (allocated(rfields(i)%field)) deallocate(rfields(i)%field)
            if (allocated(b(i)%river%obslim)) then
                allocate(rfields(i)%field(size(b(i)%river%obslim)))
                rfields(i)%field = b(i)%river%obslim
            endif
        enddo
        call create_arrays(self%watershed_tree%nwatershed, rfields, abas%river%obslim)

        do i = 1, self%watershed_tree%nwatershed
            if (allocated(rfields(i)%field)) deallocate(rfields(i)%field)
            if (allocated(b(i)%gw%obslim)) then
                allocate(rfields(i)%field(size(b(i)%gw%obslim)))
                rfields(i)%field = b(i)%gw%obslim
            endif
        enddo
        call create_arrays(self%watershed_tree%nwatershed, rfields, abas%gw%obslim)

        abas%is_confluence = maxcount(b%is_confluence)
        abas%unit_time_step = maxcount(b%unit_time_step)

        abas%forecast%groundwater%halflife = maxcount(b%forecast%groundwater%halflife)
        abas%forecast%groundwater%halflife_estimation = maxcount(b%forecast%groundwater%halflife_estimation)
        abas%forecast%river%halflife = maxcount(b%forecast%river%halflife)
        abas%forecast%river%halflife_estimation = maxcount(b%forecast%river%halflife_estimation)

        abas%forecast%variable = maxcount(b%forecast%variable)

        abas%correction%area = maxcount(b%correction%area)
        abas%correction%rainfall = maxcount(b%correction%rainfall)
        abas%correction%pet = maxcount(b%correction%pet)

        abas%river%weight = maxcount(b%river%weight)
        abas%river%area = maxcount(b%river%area)
        abas%river%exchange_riverflow = maxcount(b%river%exchange_riverflow)
        abas%river%concentration%time = maxcount(b%river%concentration%time)
        abas%river%propagation%time = maxcount(b%river%propagation%time)

        abas%thornthwaite%capacity = maxcount(b%thornthwaite%capacity)

        abas%edijatno%capacity = maxcount(b%edijatno%capacity)
        abas%edijatno%pet_decrease = maxcount(b%edijatno%pet_decrease)

        abas%transfer%runoffseepage = maxcount(b%transfer%runoffseepage)
        abas%transfer%halflife%time = maxcount(b%transfer%halflife%time)
        abas%transfer%overflow%loss = maxcount(b%transfer%overflow%loss)
        abas%transfer%overflow%threshold = maxcount(b%transfer%overflow%threshold)
        abas%transfer%overflow%halflife%time = maxcount(b%transfer%overflow%halflife%time)

        abas%gw%observed_reservoir = maxcount(b%gw%observed_reservoir)
        abas%gw%direct_pumping = maxcount(b%gw%direct_pumping)
        abas%gw%weight = maxcount(b%gw%weight)
        abas%gw%base_level = maxcount(b%gw%base_level)
        abas%gw%storage%regression = maxcount(b%gw%storage%regression)
        abas%gw%storage%coefficient = maxcount(b%gw%storage%coefficient)

        ! If watersheds have different number of gw reservoirs,
        ! "all" keeps the minimum number of gw reservoirs
        nres = self%watershed_tree%tsizes%ngw_reservoir
        do i = 1, self%watershed_tree%tsizes%ngw_reservoir
            do j = 1, self%watershed_tree%nwatershed
                if (i > size(b(j)%gw%res)) then
                    nres = i - 1
                    exit
                endif
            enddo
        enddo

        allocate(abas%gw%res(nres))
        allocate(ttime(5, self%watershed_tree%nwatershed))

        do i = 1, nres
            do j = 1, size(b)
                ttime(1, j) = b(j)%gw%res(i)%halflife%tbaseflow
                ttime(2, j) = b(j)%gw%res(i)%halflife%tdrain
                ttime(3, j) = b(j)%gw%res(i)%exchanges
                ttime(4, j) = b(j)%gw%res(i)%overflow%threshold
                ttime(5, j) = b(j)%gw%res(i)%overflow%halflife%time
            enddo
            abas%gw%res(i)%halflife%tbaseflow = maxcount(ttime(1, :))
            abas%gw%res(i)%halflife%tdrain = maxcount(ttime(2, :))
            abas%gw%res(i)%exchanges = maxcount(ttime(3, :))
            abas%gw%res(i)%overflow%threshold = maxcount(ttime(4, :))
            abas%gw%res(i)%overflow%halflife%time = maxcount(ttime(5, :))
        enddo

        abas%snow%correction%temperature = maxcount(b%snow%correction%temperature)
        abas%snow%correction%evaporation = maxcount(b%snow%correction%evaporation)
        abas%snow%correction%rainfall_melting = maxcount(b%snow%correction%rainfall_melting)
        abas%snow%degree_day%coefficient = maxcount(b%snow%degree_day%coefficient)
        abas%snow%degree_day%temperature = maxcount(b%snow%degree_day%temperature)
        abas%snow%max_retention = maxcount(b%snow%max_retention)
        abas%snow%soil_melting = maxcount(b%snow%soil_melting)

        abas%pumping%river%coefficient = maxcount(b%pumping%river%coefficient)
        abas%pumping%river%halflife_rise%time = maxcount(b%pumping%river%halflife_rise%time)
        abas%pumping%river%halflife_fall%time = maxcount(b%pumping%river%halflife_fall%time)
        abas%pumping%gw%coefficient = maxcount(b%pumping%gw%coefficient)
        abas%pumping%gw%halflife_rise%time = maxcount(b%pumping%gw%halflife_rise%time)
        abas%pumping%gw%halflife_fall%time = maxcount(b%pumping%gw%halflife_fall%time)

        ! If watersheds have different number of gw influences
        ! "all" keeps the minimum number of gw influences
        nres = self%watershed_tree%tsizes%nmax_infl
        if (nres > 0) then
            ! At least one influences array size greater than 0
            do i = 1, self%watershed_tree%tsizes%nmax_infl
                do j = 1, self%watershed_tree%nwatershed
                    if (allocated(b(j)%influences%gw)) then
                        if (i > size(b(j)%influences%gw)) then
                            nres = i - 1
                            exit
                        endif
                    endif
                enddo
            enddo

            allocate(abas%influences%gw(nres))
            if (allocated(ttime)) deallocate(ttime)
            allocate(ttime(3, self%watershed_tree%nwatershed))

            do i = 1, nres
                do j = 1, size(b)
                    if (allocated(b(j)%influences%gw)) then
                        ttime(1, j) = b(j)%influences%gw(i)%coefficient
                        ttime(2, j) = b(j)%influences%gw(i)%halflife_rise%time
                        ttime(3, j) = b(j)%influences%gw(i)%halflife_fall%time
                    else
                        ttime(:, j) = Parameter() ! Dummy parameter
                    endif
                enddo
                abas%influences%gw(i)%coefficient = maxcount(ttime(1, :))
                abas%influences%gw(i)%halflife_rise%time = maxcount(ttime(2, :))
                abas%influences%gw(i)%halflife_fall%time = maxcount(ttime(3, :))
            enddo
        endif

        end associate
    end subroutine

end module mod_watershed_record