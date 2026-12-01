package com.vistara.ads.publisher;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PayoutMethodRepository extends JpaRepository<PayoutMethod, String> {
    List<PayoutMethod> findByPublisherId(String publisherId);
}
