package com.vistara.ads.advertiser;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CreativeRepository extends JpaRepository<Creative, String> {
    List<Creative> findByCampaignId(String campaignId);
    List<Creative> findByCampaignIdAndStatus(String campaignId, String status);
    List<Creative> findByCampaignIdAndStatusIn(String campaignId, List<String> statuses);
    List<Creative> findByStatus(String status);
}
