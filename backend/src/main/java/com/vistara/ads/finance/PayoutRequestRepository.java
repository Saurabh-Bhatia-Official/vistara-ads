package com.vistara.ads.finance;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PayoutRequestRepository extends JpaRepository<PayoutRequest, String> {
    List<PayoutRequest> findByPublisherId(String publisherId);
    List<PayoutRequest> findByStatus(String status);
}
