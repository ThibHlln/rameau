program main
    use mod_main
    use serde_error

    implicit none

    integer :: ilength
    integer :: ierr = 0

    integer :: iul

    character(len=1024) :: file_toml
    character(len=1024) :: toto

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr /= 0) then
        error stop "error in command argument"
    end if

    call load_model_from_toml(trim(file_toml))
    if (allocated(error)) then
        error stop error%message
    endif

    call init_model()
    if (allocated(error)) then
        error stop error%message
    endif

    if (com%opt%maxit > 0) then
        call optimize_model()
        if (allocated(error)) then
            error stop error%message
        endif
    endif
    if (com%forecast%forecast) then
        call forecast_model()
        if (allocated(error)) then
            error stop error%message
        endif
        call write_forecast_outputs()
        if (allocated(error)) then
            error stop error%message
        endif
    else
        call run_model()
        call write_model_outputs()
        if (allocated(error)) then
            error stop error%message
        endif
    endif

end program
