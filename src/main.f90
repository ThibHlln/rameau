program main
    use iso_fortran_env, only : stderr => error_unit, stdout => output_unit

    use mod_main
    use serde_error

    implicit none

    integer :: ilength
    integer :: ierr = 0

    integer :: iul

    character(len=1024) :: file_toml

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr /= 0) then
        error stop "error in command argument"
    end if

    call init_model(trim(file_toml))
    if (allocated(error)) then
        error stop error%message
    endif

    if (com%opt%maxit > 0) then
        call optimize_model()
        if (allocated(error)) then
            error stop error%message
        endif
    endif

    ! Run
    call run_model()

    ! Outputs
    open(file="toto.toml", newunit=iul)
    call com%dump(iul)
    call bas%dump_basin(iul, simc%sim%basin_tree)
    close(iul)

    call flush_model()
end program
