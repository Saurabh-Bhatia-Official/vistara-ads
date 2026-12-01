package com.vistara.ads.support;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SupportTicketRepository extends JpaRepository<SupportTicket, String> {
    List<SupportTicket> findByUserIdOrderByUpdatedAtDesc(String userId);
    List<SupportTicket> findAllByOrderByUpdatedAtDesc();
}
