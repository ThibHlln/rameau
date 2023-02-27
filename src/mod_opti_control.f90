module mod_opti_control
    use mod_opti_date
    use mod_rosenbrock
    use mod_config

    implicit none

    type(Rosenbrock) :: rosen

contains
    subroutine optimize(sim)
        type(Simulation), intent(inout) :: sim

        logical, allocatable :: mask_basin(:)
        integer :: i

        allocate(mask_basin(basin_tree%nbasin))
        mask_basin(:) = .true.
        call rosen%init(sim, mask_basin)
        if (opti_sel_basin == "all") then
            call rosen%rosace_argum_tol_opt(1e-6)
            sim%basin_tree%basins(:) = rosen%sim%basin_tree%basins(:)
        else if (opti_sel_basin == "independent") then
            do i = 1, sim%basin_tree%nbasin
                mask_basin(:) = .false.
                mask_basin(i) = .true.
                call rosen%update_mask(mask_basin)
                call rosen%rosace_argum_tol_opt(1e-6)
                sim%basin_tree%basins(i) = rosen%sim%basin_tree%basins(i)
            enddo
        else if (opti_sel_basin == "strahler") then
            do i = 1, maxval(sim%basin_tree%basins(:)%strahler_order)
                mask_basin(:) = .false.
                where(basin_tree%basins(:)%strahler_order == i) mask_basin(:) = .true.
                call rosen%update_mask(mask_basin)
                call rosen%rosace_argum_tol_opt(1e-6)
                where(basin_tree%basins(:)%strahler_order == i) sim%basin_tree%basins(:) = rosen%sim%basin_tree%basins(:)
            enddo
        endif
    end subroutine

end module mod_opti_control