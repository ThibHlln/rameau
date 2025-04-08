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
program main
    use iso_fortran_env, only: stdout => output_unit
    use mod_main
    use serde_error

    use mod_keywords
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation
    use mod_model
    use mod_io, only: create_directory

    implicit none

    integer :: ilength
    integer :: ierr = 0

    character(len=1024) :: file_toml
    character(len=:), allocatable :: dir

    allocate(model::my_model)

    call get_command_argument(1, file_toml, ilength, ierr)
    if (ierr == 0) then
        select case (file_toml)
            case ('-h', '--help')
                call print_help()
                stop
        end select
    else
        call print_help()
        stop
    end if


    call my_model%load_from_toml(trim(file_toml), error)
    if (allocated(error)) stop error%message

    if (my_model%fcast_opts%forecast) then
        allocate(forecast_simulation::my_sim)
    else if (my_model%opti_opts%maxit > 0) then
        allocate(opti_simulation::my_sim)
    else
        allocate(simulation::my_sim)
    endif

    select type(my_sim)
    class is (opti_simulation)
        if (my_model%opti_opts%maxit > 0) then
            call my_model%run_optimization(my_sim, error)
            if (allocated(error)) stop error%message
            my_model%watershed_tree = my_sim%watershed_tree
        endif
    type is (simulation)
        call my_model%run_simulation(my_sim, error)
        if (allocated(error)) stop error%message
    end select

    select type(my_sim)
    type is (forecast_simulation)
        call my_model%run_forecast(my_sim, error)
        if (allocated(error)) stop error%message
    end select

    dir = "outputs-"//trim(my_model%sim_opts%name)
    call create_directory(dir, error)
    if (allocated(error)) stop error%message

    select type(my_sim)
    type is (simulation)
        call my_sim%write_simulation_outputs( &
            dir, my_model%opti_opts, my_model%fcast_opts, error &
        )
    class is (opti_simulation)
        if (my_model%opti_opts%maxit > 0) then
            call my_sim%write_simulation_outputs( &
                dir, my_model%opti_opts, my_model%fcast_opts, error &
            )
            call my_sim%write_opti_simulation_outputs(dir)
        endif
    type is (forecast_simulation)
        call my_sim%write_forecast_simulation_outputs(dir, error)
    end select
    if (allocated(error)) stop error%message

    deallocate(my_sim)
    deallocate(my_model)

end program
