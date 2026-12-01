package com.vistara.ads.advertiser;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AudienceSegmentRepository extends JpaRepository<AudienceSegment, String> {
    List<AudienceSegment> findByAdvertiserId(String advertiserId);
}
