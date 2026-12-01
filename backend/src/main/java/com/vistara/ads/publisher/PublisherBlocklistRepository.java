package com.vistara.ads.publisher;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PublisherBlocklistRepository extends JpaRepository<PublisherBlocklist, String> {
    List<PublisherBlocklist> findByPublisherId(String publisherId);
}
