package com.vistara.ads.finance;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface RevenueShareRuleRepository extends JpaRepository<RevenueShareRule, String> {
    Optional<RevenueShareRule> findFirstByIsActiveTrueOrderByEffectiveFromDesc();
}
