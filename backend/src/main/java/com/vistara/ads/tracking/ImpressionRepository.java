package com.vistara.ads.tracking;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ImpressionRepository extends JpaRepository<Impression, String> {
    List<Impression> findByPlacementId(String placementId);
    List<Impression> findByCampaignId(String campaignId);
    boolean existsByRequestId(String requestId);
    long countByPlacementId(String placementId);
    long countByCampaignId(String campaignId);
}
