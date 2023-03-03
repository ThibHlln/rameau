module mod_tomlconfig
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit

    use datetime_module
    use tomlf

    use mod_io, only : open_file

    use mod_parameter
    use mod_config

    implicit none
    
    private

    type(toml_table), allocatable :: table

    integer :: stat

    public :: config_open
    public :: config_read_root
    public :: config_read_files
    public :: config_read_basins
    public :: config_read_dates

contains
    
    subroutine config_open(file_toml)
        character(len=256), intent(in) :: file_toml

        type(toml_error), allocatable :: error
        integer :: iul

        ! Open toml file parameter
        call open_file(file_toml, iul)

        ! Read data
        call toml_parse(table, iul, error)
        close(iul)
        if (allocated(error)) then
            write(stderr, '(a)') 'Error: '//error%message
            error stop
        end if
    end subroutine config_open

    subroutine config_read_root()
        logical :: toggle(1)
        type(toml_datetime) :: dt

        call get_value(table, "name", name, "simulation", stat=stat)
        call check_error_format_key("name")

        if (table%has_key("meteo_files")) then
            call read_toggle(table, "meteo_files", toggle)
            meteo_files = toggle(1)
        endif
        call get_value(table, "maxit", maxit, 0, stat=stat)
        call check_error_format_key("maxit")

        if (table%has_key("optimization_starting_date")) then
            call get_value(table, "optimization_starting_date", dt)
            call check_error_format_key("optimization_starting_date")

            opti_starting_date%date = datetime( &
                year=dt%date%year, month=dt%date%month, day=dt%date%day, &
                hour=max(dt%time%hour, 0), minute=max(dt%time%minute, 0), second=max(dt%time%second, 0) &
            )
            opti_starting_date%exist = .true.
        endif

        if (table%has_key("optimization_ending_date")) then
            call get_value(table, "optimization_ending_date", dt)
            call check_error_format_key("optimization_ending_date")

            opti_ending_date%date = datetime( &
                year=dt%date%year, month=dt%date%month, day=dt%date%day, &
                hour=max(dt%time%hour, 0), minute=max(dt%time%minute, 0), second=max(dt%time%second, 0) &
            )
            opti_ending_date%exist = .true.
        endif

        call get_value(table, "optimization_starting_cycle", opti_starting_cycle, 0, stat=stat)
        call check_error_format_key("optimization_starting_cycle")

        call get_value(table, "optimization_river_trans", opti_river_trans, "no", stat=stat)
        call check_error_format_key("optimization_river_trans")

        call get_value(table, "optimization_selected_basins", opti_sel_basin, "all", stat=stat)
        call check_error_format_key("optimization_selected_basins")
    end subroutine config_read_root

    subroutine config_read_files()
        type(toml_table), pointer :: child

        call get_value(table, "files", child, requested=.false.)
        if (.not. associated(child)) then
            write(stderr, *) 'Error: table "files" required'
            error stop
        end if

        call table_file(child, 'rainfall', file_rainfall)
        call table_file(child, 'evapotranspiration', file_pet)
        call table_file(child, 'basins_tree', file_tree)
        call table_file(child, 'river_observation', file_riverobs, .false.)
        call table_file(child, 'river_pumping', file_riverpumping, .false.)
    end subroutine config_read_files

    subroutine config_read_dates()
        type(toml_table), pointer :: child
        type(toml_table), pointer :: child2
        type(toml_key), allocatable :: list(:)
        type(toml_datetime) :: dt

        integer :: days = 1
        integer :: hours = 0
        integer :: minutes = 0
        integer :: seconds = 0

        starting_date = datetime(year=1900, month=1, day=1, hour=0, minute=0, second=0)
        constant_deltat = 86400.

        call get_value(table, "dates", child, requested=.false.)

        if (associated(child)) then
            call get_value(child, "starting_date", dt)
            call check_error_format_key("starting_date")
            starting_date = datetime( &
                year=dt%date%year, month=dt%date%month, day=dt%date%day, &
                hour=max(dt%time%hour, 0), minute=max(dt%time%minute, 0), second=max(dt%time%second, 0) &
            )
            constant_deltat = seconds + 60 * minutes + 3600 * hours + 86400 * days
            call get_value(child, "timestep", child2, requested=.false.)
            if (associated(child2)) then
                call get_value(child2, "days", days, stat=stat)
                call check_error_format_key("days")
                call get_value(child2, "hours", hours, stat=stat)
                call check_error_format_key("hours")
                call get_value(child2, "minutes", minutes, stat=stat)
                call check_error_format_key("minutes")
                call get_value(child2, "seconds", seconds, stat=stat)
                call check_error_format_key("seconds")
            endif
        endif
    end subroutine config_read_dates

    subroutine config_read_basins()
        type(toml_table), pointer :: child
        type(toml_table), pointer :: child2
        type(toml_key), allocatable :: list(:)

        logical :: is_basin
        integer :: ipos
        integer :: i

        call get_value(table, "basin", child)
        call child%get_keys(list)

        do i = 1, size(list)
            is_basin = .false.
            call get_value(child, list(i)%key, child2)
            if (list(i)%key == 'all') then
                call table_basin(child2, 1, basin_tree%nbasin)
            else
                call basin_exists_in_toml(list(i)%key, is_basin, ipos)
                if (is_basin) then
                    call table_basin(child2, ipos, ipos)
                else
                    write(stdout, *) "Warning: basin ", list(i)%key, " in toml file not found"
                endif
            endif
        enddo
    end subroutine config_read_basins

    subroutine table_file(child, key, file, required)
        type(toml_table), intent(inout) :: child
        character(len=*), intent(in) :: key
        character(len=:), allocatable, intent(inout) :: file
        logical, intent(in), optional :: required

        logical :: req

        req = .true.
        if (present(required)) req = required

        if (req) then
            call check_error_required_key(child, key)
        endif
        call get_value(child, key, file, stat=stat)
        call check_error_format_key(key)
    end subroutine table_file

    subroutine table_basin(child, first_id, last_id)
        type(toml_table), intent(inout) :: child
        integer, intent(in) :: first_id
        integer, intent(in) :: last_id

        type(toml_table), pointer :: child2
        type(toml_table), pointer :: child3
        type(toml_key), allocatable :: list(:)
        integer :: i
        logical :: ltoggle
        integer :: id

        call read_bound_parameter(child, "time_concentration", &
            basin_tree%basins(first_id:last_id)%concentration%time)

        call read_bound_parameter(child, "time_propagation", &
            basin_tree%basins(first_id:last_id)%propagation%time)

        call read_bound_parameter(child, "area", &
            basin_tree%basins(first_id:last_id)%area)
        
        call read_bound_parameter(child, "minimum_riverflow", &
            basin_tree%basins(first_id:last_id)%minimum_riverflow)

        call get_value(child, "thornthewaite", child2)
        call child2%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "capacity") then
                call read_bound_parameter(child2, "capacity", &
                    basin_tree%basins(first_id:last_id)%thornthewaite_reservoir%capacity)
            endif
        enddo

        call get_value(child, "progressive", child2)
        call child2%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "capacity") then
                call read_bound_parameter(child2, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%edijatno_reservoir%capacity)
            elseif (list(i)%key == "pet_decrease") then
                call read_toggle(child2, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%edijatno_reservoir%pet_decrease)
            endif
        enddo

        call get_value(child, "transfer", child2)
        call child2%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "runoffseepage") then
                call read_bound_parameter(child2, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%transfer_reservoir%runoffseepage)
            elseif (list(i)%key == "halflife") then
                call read_bound_parameter(child2, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%transfer_reservoir%halflife%time)
            endif
        enddo

        call get_value(child, "correction", child2)
        call child2%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "rainfall") then
                call read_bound_parameter(child2, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%correction_rainfall)
            elseif (list(i)%key == "pet") then
                call read_bound_parameter(child2, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%correction_pet)
            elseif (list(i)%key == "area") then
                call read_bound_parameter(child2, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%correction_area)
            endif
        enddo

        call get_value(child, "meteo", child2)
        call child2%get_keys(list)
        do i = 1, last_id - first_id + 1
            id = first_id + (i - 1)
            call read_array(child2, "columns", list, id, id, &
                basin_tree%basins(id)%zones)
            call read_array(child2, "weights", list, id, 1, &
                basin_tree%basins(id)%weights)
        enddo
        if (size(basin_tree%basins(id)%zones) /= size(basin_tree%basins(id)%weights)) then
            write(stderr, "(A, I5, A)") "Error: meteo.columns and meteo.weights arrays for basin ", &
                basin_tree%basins(id)%id_basin, " must have the same size."
            error stop
        endif

        call get_value(child, "pumping", child2)
        call get_value(child2, "river", child3)
        call child3%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "coefficient") then
                call read_bound_parameter(child3, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%rivpumping_reservoir%coefficient)
            elseif (list(i)%key == "halflife_rise") then
                call read_bound_parameter(child3, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%rivpumping_reservoir%halflife_rise%time)
            elseif (list(i)%key == "halflife_fall") then
                call read_bound_parameter(child3, list(i)%key, &
                    basin_tree%basins(first_id:last_id)%rivpumping_reservoir%halflife_fall%time)
            endif
        enddo
    end subroutine table_basin

    subroutine read_array(child, key, list, id, default_value, arr_data)
        type(toml_table), intent(inout) :: child
        character(len=*), intent(in) :: key
        type(toml_key), intent(in) :: list(:)
        integer, intent(in) :: id
        integer, intent(in) :: default_value
        real, allocatable, intent(inout) :: arr_data(:)

        integer :: i
        type(toml_array), pointer :: array

        do i = 1, size(list)
            if (list(i)%key == key) then
                call get_value(child, list(i)%key, array, stat=stat, requested=.false.)
                if (associated(array)) then
                    call get_value(array, arr_data)
                else
                    call check_error_format_key(key)
                endif
            endif
        enddo
        if (.not. allocated(arr_data)) then
            allocate(arr_data(1))
            arr_data(1) = default_value
        endif
    end subroutine read_array

    subroutine read_toggle(child, key, ltoggle)
        type(toml_table), intent(inout) :: child
        character(len=*), intent(in) :: key
        logical, intent(inout) :: ltoggle(:)

        real :: xval
        logical :: lval
        character(len=:), allocatable :: yval

        call get_value(child, key, lval, stat=stat)
        if (stat == 0) then
            ltoggle(:) = lval
            return
        endif

        call get_value(child, key, xval, stat=stat)
        if (stat == 0) then
            if (xval <= 0) then
                ltoggle(:) = .false.
            else
                ltoggle(:) = .true.
            endif
            return
        endif

        call get_value(child, key, yval, stat=stat)
        if (stat == 0) then
            if ((yval == "n") .or. (yval == "N")) then
                ltoggle(:) = .false.
            else if ((yval == "o") .or. (yval == "O") .or. (yval == "y") .or. (yval == "Y")) then
                ltoggle(:) = .true.
            else
                stat = -1
            endif
        endif

        call check_error_format_key(key)

    end subroutine read_toggle

    subroutine read_bound_parameter(child, key, param)
        type(toml_table), intent(inout) :: child
        character(len=*), intent(in) :: key
        class(parameter), intent(inout) :: param(:)

        type(toml_key), allocatable :: list(:)
        type(toml_table), pointer :: child2

        integer :: i
        real :: val

        call get_value(child, key, child2, requested=.false., stat=stat)
        if (.not. associated(child2)) then
            if (stat /= 0) then
                call check_error_format_table(key)
            else
                return
            endif
        endif

        call child2%get_keys(list)

        do i = 1, size(list)
            call get_value(child2, list(i)%key, val, stat=stat)
            call check_error_format_key(list(i)%key)

            if (list(i)%key == 'value') then
                param(:)%value = val
            else if (list(i)%key == 'opti') then
                param(:)%opti = val
            else if (list(i)%key == 'lower') then
                param(:)%lower  = val
            else if (list(i)%key == 'upper') then
                param(:)%upper  = val
            endif
        enddo

    end subroutine read_bound_parameter

    subroutine basin_exists_in_toml(str, is_basin, num)
        implicit none

        character(len=*), intent(in) :: str
        logical, intent(out) :: is_basin
        integer, intent(out) :: num

        integer :: i
        integer :: ierr
        logical :: mask(basin_tree%nbasin)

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
    end subroutine basin_exists_in_toml

    subroutine check_error_format_key(key)
        character(len=*) :: key
        if (stat /= 0) then
            write(stderr, *) 'Error: invalid value for the key "', key, '".'
            error stop
        endif
    end subroutine check_error_format_key

    subroutine check_error_format_table(key)
        character(len=*) :: key
        if (stat /= 0) then
            write(stderr, *) 'Error: table required for the key "', key, '".'
            error stop
        endif
    end subroutine check_error_format_table

    subroutine check_error_required_key(child, key)
        type(toml_table), intent(inout) :: child
        character(len=*) :: key
        if (.not. child%has_key(key)) then
            write(stderr, *) 'Error: key "', key, '" required.'
            error stop
        endif
    end subroutine check_error_required_key

end module mod_tomlconfig
