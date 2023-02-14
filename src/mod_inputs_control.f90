module mod_inputs_control
    use iso_fortran_env, only : stderr => error_unit

    use mod_input
    use mod_io
    use mod_simulation
    
    implicit none

contains

    subroutine initialize_inputs_data()
        if (meteo_files) then
            call read_meteo_files(rainfall, file_rainfall, basin_tree)
            call read_meteo_files(pet, file_pet, basin_tree)
        else
            rainfall%file = file_rainfall
            pet%file = file_pet
            call rainfall%read_data(basin_tree)
            call pet%read_data(basin_tree)
        endif
        call check_input_timesteps(pet)
        allocate(deltat(rainfall%ntimesteps))
        deltat(:rainfall%ntimesteps - 1) = rainfall%dates(2:) - rainfall%dates(:rainfall%ntimesteps-1)
        deltat(rainfall%ntimesteps) = deltat(rainfall%ntimesteps - 1)

    end subroutine initialize_inputs_data

    subroutine read_meteo_files(global, file_meteo, basin)
        type(Input), intent(inout) :: global
        character(len=*), intent(in) :: file_meteo
        type(BasinTree), intent(in) :: basin

        type(Input) :: local
        character(len=256) :: file
        integer :: nlines
        integer :: iul
        integer :: ierr
        integer :: i, j
        integer :: pindice
        integer :: indice
        integer :: ntimesteps = 0

        global%ntimesteps = 0
        call count_lines(file_meteo, nlines)
        call open_file(file_meteo, iul)
        do i = 1, nlines
            read(iul, *, iostat=ierr) file
            call count_lines(file, ntimesteps)
            global%ntimesteps = global%ntimesteps + ntimesteps
        enddo
        rewind iul
        do i = 1, nlines
            indice = 0
            pindice = 0
            read(iul, *, iostat=ierr) file
            local%file = file
            call local%read_data(basin)
            if (i == 1) then
                global%nbasin = local%nbasin
                call global%allocate()
            else
                if (global%nbasin /= local%nbasin) then
                    write(stderr, *) "Error: inconsistent number of columns in input files"
                endif
            endif
            do j = 1, local%ntimesteps
                indice = pindice + j
                global%dates(indice) = local%dates(j)
                global%data(indice, :) = local%data(indice, :)
            enddo
            pindice = indice
        enddo
    end subroutine read_meteo_files
    
    subroutine check_input_timesteps(field)
        type(Input), intent(in) :: field
        logical :: mask(rainfall%ntimesteps)
        character(len=256) :: label

        write(label, *) 'Error: dates between ', &
            rainfall%file, ' and ', field%file, ' are inconsistent'

        if (size(rainfall%dates(:)) /= size(field%dates(:))) then
            write(stderr, *) trim(label)
            error stop
        endif

        mask(:) = .false.
        where(rainfall%dates(:) /= field%dates(:)) mask(:) = .true.
        if (any(mask)) then
            write(stderr, *) trim(label)
            error stop
        endif

    end subroutine check_input_timesteps

end module mod_inputs_control