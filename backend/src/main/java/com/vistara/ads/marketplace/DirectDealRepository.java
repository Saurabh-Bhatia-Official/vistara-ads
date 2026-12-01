package com.vistara.ads.marketplace;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface DirectDealRepository extends JpaRepository<DirectDeal, String> {
    List<DirectDeal> findByAdvertiserId(String advertiserId);
    List<DirectDeal> findByPublisherId(String publisherId);
    List<DirectDeal> findByPlacementIdAndStatus(String placementId, String status);
}
