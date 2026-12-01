package com.vistara.ads.tracking;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ClickRepository extends JpaRepository<Click, String> {
    List<Click> findByPlacementId(String placementId);
    List<Click> findByCampaignId(String campaignId);
    long countByPlacementId(String placementId);
    long countByCampaignId(String campaignId);
}
