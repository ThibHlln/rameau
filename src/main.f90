program main
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit

    use mod_main
    use serde_error

    implicit none

    type(error_type), allocatable :: error

    integer :: ilength
    integer :: ierr = 0

    integer :: iul

    character(len=1024) :: file_toml

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr /= 0) then
        error stop "error in command argument"
    end if

    call init_model(trim(file_toml), error)
    if (allocated(error)) then
        error stop error%message
    endif

    if (com%opt%maxit > 0) then
        call optimize_model(error)
        if (allocated(error)) then
            error stop error%message
        endif
    endif

    ! Run
    call run_model()

    ! Outputs
    open(file="toto.toml", newunit=iul)
    call com%dump(iul)
    call bas%dump_basin(iul, sim%basin_tree)
    close(iul)

    block
        real, allocatable :: na(:)
        allocate(na(bas%basin_tree%nbasin))
        if (allocated(riverobs%data)) then
            print*, rosen%iopti_start, rosen%iopti_end
            na = nash(riverobs%data(rosen%iopti_start:rosen%iopti_end, :), riverflow%data(rosen%iopti_start:rosen%iopti_end, :), -2)
            print*, "river ", na
        endif
        if (allocated(groundwaterobs%data)) then
            na = nash(groundwaterobs%data(rosen%iopti_start:rosen%iopti_end, :), watertable%data(rosen%iopti_start:rosen%iopti_end, :), 9999)
            print*, "groundwater ", na
        endif
    end block

    call flush_model()
end program
