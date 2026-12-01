package com.vistara.ads.policy;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ViolationRepository extends JpaRepository<Violation, String> {
    List<Violation> findByUserId(String userId);
    List<Violation> findByStatus(String status);
}
