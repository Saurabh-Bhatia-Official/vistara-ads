package com.vistara.ads.advertiser;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface AbExperimentRepository extends JpaRepository<AbExperiment, String> {
    List<AbExperiment> findByAdvertiserIdOrderByCreatedAtDesc(String advertiserId);
}
