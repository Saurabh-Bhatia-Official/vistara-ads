package com.vistara.ads.policy;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AppealRepository extends JpaRepository<Appeal, String> {
    List<Appeal> findByViolationId(String violationId);
    List<Appeal> findByStatus(String status);
}
