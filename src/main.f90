program main
    use mod_main
    use serde_error

    use mod_keywords

    implicit none

    integer :: ilength
    integer :: ierr = 0

    character(len=1024) :: file_toml

    call init_keywords()

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr /= 0) then
        error stop "Error in command-line"
    end if

    call my_model%load_from_toml(trim(file_toml), error)
    if (allocated(error)) then
        error stop error%message
    endif

    if (my_model%optic%opt%maxit > 0) then
        call my_model%run_optimization_from_toml(my_sim, error)
    else
        call my_model%run_simulation(my_model%name, my_sim)
    endif
    if (allocated(error)) then
        error stop error%message
    endif

    if (my_model%forecastc%fcast%forecast) then
        call my_model%run_forecast_from_toml(my_sim, error)
        if (allocated(error)) then
            error stop error%message
        endif
    endif

    call my_model%write_outputs_from_toml(my_sim, error)
    if (allocated(error)) then
        error stop error%message
    endif

end program
