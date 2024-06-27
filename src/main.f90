program main
    use iso_fortran_env, only: stdout => output_unit
    use mod_main
    use serde_error

    use mod_keywords
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation

    implicit none

    integer :: ilength
    integer :: ierr = 0

    character(len=1024) :: file_toml

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr == 0) then
        select case (file_toml)
            case ('-h', '--help')
                call print_help()
                stop
            case ('-v', '--version')
                write(stdout, '(A)') release
                stop
        end select
    else
        call print_help()
        stop
    end if


    call my_model%load_from_toml(trim(file_toml), error)
    if (allocated(error)) then
        stop error%message
    endif

    if (my_model%forecastc%fcast%forecast) then
        allocate(forecast_simulation::my_sim)
    else if (my_model%optic%opt%maxit > 0) then
        allocate(opti_simulation::my_sim)
    else
        allocate(simulation::my_sim)
    endif

    select type(my_sim)
    class is (opti_simulation)
        if (my_model%optic%opt%maxit > 0) then
            call my_model%run_optimization(my_sim, error)
            if (allocated(error)) then
                stop error%message
            endif
            my_model%watershed_tree = my_sim%watershed_tree
        endif
    type is (simulation)
        call my_model%run_simulation(my_sim, error)
        if (allocated(error)) then
            stop error%message
        endif
    end select

    select type(my_sim)
    type is (forecast_simulation)
        call my_model%run_forecast(my_sim, error)
        if (allocated(error)) then
            stop error%message
        endif
    end select

    call my_model%write_outputs_from_toml(my_sim, error)
    if (allocated(error)) then
        stop error%message
    endif

end program
