package com.vistara.ads.tracking;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ConversionRepository extends JpaRepository<Conversion, String> {
    List<Conversion> findByCampaignId(String campaignId);
    long countByCampaignId(String campaignId);
}
