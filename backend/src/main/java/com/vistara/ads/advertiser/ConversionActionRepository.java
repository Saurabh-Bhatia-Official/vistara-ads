package com.vistara.ads.advertiser;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ConversionActionRepository extends JpaRepository<ConversionAction, String> {
    List<ConversionAction> findByAdvertiserId(String advertiserId);
}
