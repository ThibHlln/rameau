module mod_criteria

    implicit none

    type, abstract :: abstract_criteria
        real :: nash
    end type
    type, extends(abstract_criteria) :: criteria_riverflow
        real :: nash_sqrt
        real :: nash_log
        real :: kge
        real :: kge_sqrt
        real :: kge_log
        real :: kge_2012
        real :: kge_2012_sqrt
        real :: kge_2012_log
        real :: ratio
    end type
    type, extends(abstract_criteria) :: criteria_groundwater
    end type

contains

    function ratio(obs, sim, abs)
        real, intent(in) :: obs(:, :)
        real, intent(in) :: sim(:, :)
        integer, intent(in) :: abs

        real, allocatable :: ratio(:)

        real, allocatable :: mean_obs(:)
        real, allocatable :: mean_sim(:)
        integer :: i
        logical, allocatable :: mask(:, :)

        allocate(mean_obs(size(sim, dim=2)))
        allocate(mean_sim(size(sim, dim=2)))
        allocate(ratio(size(sim, dim=2)))
        allocate(mask(size(sim, dim=1), size(sim, dim=2)))

        mask = .true.
        where(obs == abs) mask = .false.
        where(sim == abs) mask = .false.

        mean_obs(:) = 0.0
        ratio(:) = 1e+20

        mean_obs(:) = sum(obs(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))
        mean_sim(:) = sum(sim(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))

        do i = 1, size(mean_obs)
            if (all(obs(:, i) == abs)) then
                ratio(i) = 1e+20
            else
                if (mean_obs(i) /= 0.0) then
                    ratio(i) = mean_sim(i) / mean_obs(i)
                else
                    ratio(i) = 1e+20
                endif
            endif
        enddo
    end function ratio

    function kge_2012(obs, sim, abs)
        real, intent(in) :: obs(:, :)
        real, intent(in) :: sim(:, :)
        integer, intent(in) :: abs

        real, allocatable :: kge_2012(:)

        real, allocatable :: mean_obs(:)
        real, allocatable :: mean_sim(:)
        real, allocatable :: std_obs(:)
        real, allocatable :: std_sim(:)
        real, allocatable :: cov(:)
        integer :: i
        logical, allocatable :: mask(:, :)

        allocate(mean_obs(size(sim, dim=2)))
        allocate(mean_sim(size(sim, dim=2)))
        allocate(std_obs(size(sim, dim=2)))
        allocate(std_sim(size(sim, dim=2)))
        allocate(cov(size(sim, dim=2)))
        allocate(kge_2012(size(sim, dim=2)))
        allocate(mask(size(sim, dim=1), size(sim, dim=2)))

        mask = .true.
        where(obs == abs) mask = .false.
        where(sim == abs) mask = .false.

        mean_obs(:) = 0.0
        kge_2012(:) = 1e+20

        mean_obs(:) = sum(obs(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))
        mean_sim(:) = sum(sim(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))

        do i = 1, size(mean_obs)
            std_obs(i) = sqrt(sum((obs(:, i) - mean_obs(i))** 2, mask=mask(:, i)))
            std_sim(i) = sqrt(sum((sim(:, i) - mean_sim(i))** 2, mask=mask(:, i)))
            cov(i) = sum( &
                (obs(:, i) - mean_obs(i)) * (sim(:, i) - mean_sim(i)), &
                mask=mask(:, i) &
            )
        enddo

        do i = 1, size(mean_obs)
            if (all(obs(:, i) == abs)) then
                kge_2012(i) = 1e+20
            else
                kge_2012(i) = 1 - sqrt( &
                    (cov(i) / (std_obs(i) * std_sim(i)) - 1) ** 2 + &
                    (mean_sim(i) / mean_obs(i) - 1) ** 2 + &
                    ( &
                        (std_sim(i) / mean_sim(i)) &
                        / (std_obs(i) / mean_obs(i)) - 1 &
                    ) ** 2 &
                )
            endif
        enddo
    end function kge_2012

    function kge(obs, sim, abs)
        real, intent(in) :: obs(:, :)
        real, intent(in) :: sim(:, :)
        integer, intent(in) :: abs

        real, allocatable :: kge(:)

        real, allocatable :: mean_obs(:)
        real, allocatable :: mean_sim(:)
        real, allocatable :: std_obs(:)
        real, allocatable :: std_sim(:)
        real, allocatable :: cov(:)
        integer :: i
        logical, allocatable :: mask(:, :)

        allocate(mean_obs(size(sim, dim=2)))
        allocate(mean_sim(size(sim, dim=2)))
        allocate(std_obs(size(sim, dim=2)))
        allocate(std_sim(size(sim, dim=2)))
        allocate(cov(size(sim, dim=2)))
        allocate(kge(size(sim, dim=2)))
        allocate(mask(size(sim, dim=1), size(sim, dim=2)))

        mask = .true.
        where(obs == abs) mask = .false.
        where(sim == abs) mask = .false.

        mean_obs(:) = 0.0
        kge(:) = 1e+20

        mean_obs(:) = sum(obs(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))
        mean_sim(:) = sum(sim(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))

        do i = 1, size(mean_obs)
            std_obs(i) = sqrt(sum((obs(:, i) - mean_obs(i))** 2, mask=mask(:, i)))
            std_sim(i) = sqrt(sum((sim(:, i) - mean_sim(i))** 2, mask=mask(:, i)))
            cov(i) = sum((obs(:, i) - mean_obs(i)) * (sim(:, i) - mean_sim(i)), mask=mask(:, i))
        enddo

        do i = 1, size(mean_obs)
            if (all(obs(:, i) == abs)) then
                kge(i) = 1e+20
            else
                kge(i) = 1 - sqrt( &
                    (cov(i) / (std_obs(i) * std_sim(i)) - 1) ** 2 + &
                    (mean_sim(i) / mean_obs(i) - 1) ** 2 + &
                    (std_sim(i) / std_obs(i) - 1) ** 2 &
                )
            endif
        enddo
    end function kge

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