package com.vistara.ads.advertiser;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CampaignRepository extends JpaRepository<Campaign, String> {
    List<Campaign> findByAdvertiserId(String advertiserId);
    List<Campaign> findByStatus(String status);
}
