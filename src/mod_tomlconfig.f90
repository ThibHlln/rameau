module mod_tomlconfig
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit

    use tomlf
    use datetime_module

    use mod_io, only : open_file
    use mod_parameter
    use mod_input
    use mod_simulation
    use mod_basin_tree, only : basins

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
        call get_value(table, "name", name, "simulation", stat=stat)
        call check_error_format_key("name")
        call get_value(table, "meteo_files", meteo_files, stat=stat)
        call check_error_format_key("meteo_files")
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
        call table_file(child, 'basins_tree', basin_tree%file)
    end subroutine config_read_files

    subroutine config_read_dates()
        type(toml_table), pointer :: child
        type(toml_table), pointer :: subtable_timestep
        type(toml_key), allocatable :: list(:)

        integer :: year = 1900
        integer :: month = 1
        integer :: day = 1

        integer :: days = 1
        integer :: hours = 0
        integer :: minutes = 0
        integer :: seconds = 0
        type(toml_datetime) :: dt

        call get_value(table, "dates", child, requested=.false.)

        if (associated(child)) then
            call get_value(child, "starting_date", dt)
            call check_error_format_key("starting_date")
            call get_value(child, "timestep", subtable_timestep, requested=.false.)
            if (associated(subtable_timestep)) then
                call get_value(subtable_timestep, "days", days, stat=stat)
                call check_error_format_key("days")
                call get_value(subtable_timestep, "hours", hours, stat=stat)
                call check_error_format_key("hours")
                call get_value(subtable_timestep, "minutes", minutes, stat=stat)
                call check_error_format_key("minutes")
                call get_value(subtable_timestep, "seconds", seconds, stat=stat)
                call check_error_format_key("seconds")
            endif
        endif

        starting_date = datetime( &
            year=dt%date%year, month=dt%date%month, day=dt%date%day, &
            hour=dt%time%hour, minute=dt%time%minute, second=dt%time%second &
        )
        constant_deltat = seconds + 60 * minutes + 3600 * hours + 86400 * days

    end subroutine config_read_dates

    subroutine config_read_basins()
        type(toml_table), pointer :: subtable_basin
        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)

        logical :: is_basin
        integer :: ipos
        integer :: i

        call get_value(table, "basin", subtable_basin)
        call subtable_basin%get_keys(list)

        do i = 1, size(list)
            is_basin = .false.
            call get_value(subtable_basin, list(i)%key, child)
            if (list(i)%key == 'all') then
                call table_basin(child, 1, basin_tree%nbasin)
            else
                call basin_exists_in_toml(list(i)%key, is_basin, ipos)
                if (is_basin) then
                    call table_basin(child, ipos, ipos)
                else
                    write(stdout, *) "Warning: basin ", list(i)%key, " in toml file not found"
                endif
            endif
        enddo
    end subroutine config_read_basins

    subroutine table_file(child, key, file)
        type(toml_table), intent(inout) :: child
        character(len=*), intent(in) :: key
        character(len=:), allocatable, intent(inout) :: file

        call check_error_required_key(child, key)
        call get_value(child, key, file, stat=stat)
        call check_error_format_key(key)
    end subroutine table_file

    subroutine table_basin(child_basin, first_id, last_id)
        type(toml_table), intent(inout) :: child_basin
        integer, intent(in) :: first_id
        integer, intent(in) :: last_id

        type(toml_table), pointer :: subtable
        type(toml_table), pointer :: child
        type(toml_key), allocatable :: list(:)
        integer :: i, j
        logical :: ltoggle

        call read_bound_parameter(child_basin, "time_concentration", &
            basins(first_id:last_id)%concentration%time)

        call read_bound_parameter(child_basin, "time_propagation", &
            basins(first_id:last_id)%propagation%time)

        call read_bound_parameter(child_basin, "area", &
            basins(first_id:last_id)%area)
        
        call read_bound_parameter(child_basin, "minimum_riverflow", &
            basins(first_id:last_id)%minimum_riverflow)

        call get_value(child_basin, "thornthewaite", subtable)
        call subtable%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "capacity") then
                call read_bound_parameter(subtable, "capacity", &
                    basins(first_id:last_id)%thornthewaite_reservoir%capacity)
            endif
        enddo

        call get_value(child_basin, "progressive", subtable)
        call subtable%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "capacity") then
                call read_bound_parameter(subtable, list(i)%key, &
                    basins(first_id:last_id)%edijatno_reservoir%capacity)
            elseif (list(i)%key == "pet_decrease") then
                call read_toggle(subtable, list(i)%key, &
                    basins(first_id:last_id)%edijatno_reservoir%pet_decrease)
            endif
        enddo

        call get_value(child_basin, "correction", subtable)
        call subtable%get_keys(list)
        do i = 1, size(list)
            if (list(i)%key == "rainfall") then
                call read_bound_parameter(subtable, list(i)%key, &
                    basins(first_id:last_id)%correction_rainfall)
            elseif (list(i)%key == "pet") then
                call read_bound_parameter(subtable, list(i)%key, &
                    basins(first_id:last_id)%correction_pet)
            elseif (list(i)%key == "area") then
                call read_bound_parameter(subtable, list(i)%key, &
                    basins(first_id:last_id)%correction_area)
            endif
        enddo

    end subroutine table_basin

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

    subroutine read_bound_parameter(table_bound, key, param)
        type(toml_table), intent(inout) :: table_bound
        character(len=*), intent(in) :: key
        type(parameter), intent(inout) :: param(:)

        type(toml_key), allocatable :: list(:)
        type(toml_table), pointer :: child

        integer :: i
        real :: val

        call get_value(table_bound, key, child, requested=.false., stat=stat)
        if (.not. associated(child)) then
            if (stat /= 0) then
                call check_error_format_table(key)
            else
                return
            endif
        endif

        call child%get_keys(list)

        do i = 1, size(list)
            call get_value(child, list(i)%key, val, stat=stat)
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
            mask = num == basins(:)%id_basin
            is_basin = any(mask)
            if (is_basin) then
                num = findloc(basins(:)%id_basin, num, dim=1)
            endif
        else
            do i=1, basin_tree%nbasin
                if (str == basins(i)%name) then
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
