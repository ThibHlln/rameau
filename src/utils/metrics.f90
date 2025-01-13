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
module mod_metrics

    implicit none

    type, abstract :: abstract_metrics
        real :: nse
    end type
    type, extends(abstract_metrics) :: metrics_riverflow
        real :: nse_sqrt
        real :: nse_log
        real :: kge
        real :: kge_sqrt
        real :: kge_log
        real :: kge_2012
        real :: kge_2012_sqrt
        real :: kge_2012_log
        real :: ratio
    end type
    type, extends(abstract_metrics) :: metrics_groundwater
    end type

contains

    function ratio(obs, sim, abs)
        real, intent(in) :: obs(:, :)
        real, intent(in) :: sim(:, :)
        real, intent(in) :: abs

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
        real, intent(in) :: abs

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
        real, intent(in) :: abs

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

    function nse(obs, sim, abs)
        real, intent(in) :: obs(:, :)
        real, intent(in) :: sim(:, :)
        real, intent(in) :: abs

        real, allocatable :: nse(:)

        real, allocatable :: mean_obs(:)
        integer :: i
        logical, allocatable :: mask(:, :)

        allocate(mean_obs(size(sim, dim=2)))
        allocate(nse(size(sim, dim=2)))
        allocate(mask(size(sim, dim=1), size(sim, dim=2)))

        mask = .true.
        where(obs == abs) mask = .false.
        where(sim == abs) mask = .false.

        mean_obs(:) = 0.0
        nse(:) = 1e+20

        mean_obs(:) = sum(obs(:, :), dim=1, mask=mask(:, :)) / &
            max(1, count(mask=mask(:, :), dim=1))
        do i = 1, size(mean_obs)
            if (all(obs(:, i) == abs)) then
                nse(i) = 1e+20
            else
                nse(i) = 1 - sum((obs(:, i) - sim(:, i))**2, mask=mask(:, i)) / &
                    sum((obs(:, i) - mean_obs(i))** 2, mask=mask(:, i))
            endif
        enddo
    end function nse

end module mod_metrics