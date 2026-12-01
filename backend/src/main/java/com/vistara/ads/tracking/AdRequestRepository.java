package com.vistara.ads.tracking;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface AdRequestRepository extends JpaRepository<AdRequest, String> {
    long countByPlacementId(String placementId);
}
