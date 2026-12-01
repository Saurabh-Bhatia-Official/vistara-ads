package com.vistara.ads.publisher;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface PublisherRepository extends JpaRepository<Publisher, String> {
    Optional<Publisher> findByUserId(String userId);
    Optional<Publisher> findByApiToken(String apiToken);
    boolean existsByApiToken(String apiToken);
}
