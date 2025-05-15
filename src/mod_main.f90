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
module mod_main
    use tomlf_error, only : toml_error

    use mod_keywords
    use mod_simulation
    use mod_opti_simulation
    use mod_forecast_simulation
    use mod_model
    use mod_io, only: create_directory

    implicit none

contains

    subroutine print_help()
        print '(a)', 'NAME'
        print '(7X, a, /)', 'rameau - hydrological modeling software'
        print '(a)', 'SYNOPSYS'
        print '(7X, a, /)', 'rameau [OPTION] ... [FILE]'
        print '(a)', 'DESCRIPTION'
        print '(7X, a, /)', 'Run the model corresponding to FILE. &
                      &Invoked without argument print this help.'
        print '(7X, a)', '-h, --help'
        print '(14X, a, /)', 'print usage information and exit'
    end subroutine print_help

    subroutine run_main(file_toml, error)
        character(len=*), intent(in) :: file_toml
        type(toml_error), allocatable, intent(out) :: error

        type(model), allocatable :: my_model
        class(simulation), allocatable :: my_sim
        character(len=:), allocatable :: dir

        allocate(model::my_model)

        call my_model%load_from_toml(trim(file_toml), error)
        if (allocated(error)) return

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
                if (allocated(error)) return
                my_model%watershed_tree = my_sim%watershed_tree
            endif
        type is (simulation)
            call my_model%run_simulation(my_sim, error)
            if (allocated(error)) return
        end select

        select type(my_sim)
        type is (forecast_simulation)
            call my_model%run_forecast(my_sim, error)
            if (my_model%opti_opts%maxit == 0) then
                my_sim%opt = my_model%opti_opts
            endif
            if (allocated(error)) return
        end select

        dir = "outputs-"//trim(my_model%sim_opts%name)
        call create_directory(dir, error)
        if (allocated(error)) return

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
        if (allocated(error)) return

        deallocate(my_sim)
        deallocate(my_model)
    end subroutine
end module mod_main