package com.vistara.ads.advertiser;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface AdvertiserRepository extends JpaRepository<Advertiser, String> {
    Optional<Advertiser> findByUserId(String userId);
}
