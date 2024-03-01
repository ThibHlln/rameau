module mod_opti_control
    use mod_opti_simulation
    use mod_optimization_settings
    use mod_rosenbrock
    use mod_states_collection

    implicit none

    type :: opti_control
        type(optimization_settings) :: opt
    contains
        procedure :: init => init_opti_control
        procedure :: optimize
    end type

contains
    subroutine init_opti_control(self, opt)
        class(opti_control), intent(inout) :: self
        type(optimization_settings), intent(in) :: opt

        self%opt = opt
    end subroutine

    subroutine optimize(self, sim, init_statesc, error)
        class(opti_control), intent(inout) :: self
        type(opti_simulation), intent(inout) :: sim
        type(states_collection), intent(in) :: init_statesc
        type(error_type), allocatable, intent(out) :: error

        type(rosenbrock) :: rosen
        logical, allocatable :: mask(:)
        integer :: i

        allocate(mask(sim%watershed_tree%nwatershed))

        ! Init optimization simulation
        call sim%init_opti(self%opt%starting_date, self%opt%ending_date, error)
        if (allocated(error)) return

        call rosen%init(sim, init_statesc, self%opt)

        if (self%opt%method == "all") then
            mask = .true.
            call rosen%update_mask(mask, error)
            if (allocated(error)) return
            call rosen%rosace_argum_tol_opt(1e-6)
            call rosen%update_opti()
        else if (self%opt%method == "independent") then
            do i = 1, sim%watershed_tree%nwatershed
                mask = .false.
                mask(i) = .true.
                call rosen%update_mask(mask, error)
                if (allocated(error)) return
                call rosen%rosace_argum_tol_opt(1e-6)
                call rosen%update_opti()
            enddo
        else if (self%opt%method == "strahler") then
            do i = 1, maxval(sim%watershed_tree%watersheds%strahler_order)
                mask = .false.
                where(sim%watershed_tree%watersheds%strahler_order == i)  &
                    mask = .true.
                call rosen%update_mask(mask, error)
                if (allocated(error)) return
                call rosen%rosace_argum_tol_opt(1e-6)
                call rosen%update_opti()
            enddo
        endif

        call rosen%finalize(sim)

        ! Last run with the latest computed parameters
        sim%local_run => local_run_standard
        call sim%super_run(init_statesc)
        call sim%set_metrics()
        call sim%set_opti_metrics()
        call sim%set_final_states()
    end subroutine

end module mod_opti_control