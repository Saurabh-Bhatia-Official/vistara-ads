package com.vistara.ads.publisher;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PlacementRepository extends JpaRepository<Placement, String> {
    List<Placement> findByPropertyId(String propertyId);
    List<Placement> findByPropertyIdIn(List<String> propertyIds);
}
