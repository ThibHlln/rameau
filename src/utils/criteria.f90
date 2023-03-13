module mod_criteria

    implicit none

contains

    function nash(obs, sim, abs)
        real, intent(in) :: obs(:, :)
        real, intent(in) :: sim(:, :)
        integer, intent(in) :: abs

        real, allocatable :: nash(:)

        real, allocatable :: mean_obs(:)
        integer :: i
        logical, allocatable :: mask(:, :)

        allocate(mean_obs(size(sim, dim=2)))
        allocate(nash(size(sim, dim=2)))
        allocate(mask(size(sim, dim=1), size(sim, dim=2)))

        mask = .true.
        where(obs == abs) mask = .false.
        where(sim == abs) mask = .false.

        mean_obs(:) = 0.0
        nash(:) = 1e+20

        mean_obs(:) = sum(obs(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))
        do i = 1, size(mean_obs)
            if (all(obs(:, i) == abs)) then
                nash(i) = 1e+20
            else
                nash(i) = 1 - sum((obs(:, i) - sim(:, i))**2, mask=mask(:, i)) / &
                    sum((obs(:, i) - mean_obs(i))** 2, mask=mask(:, i))
            endif
        enddo
    end function nash

end module mod_criteria