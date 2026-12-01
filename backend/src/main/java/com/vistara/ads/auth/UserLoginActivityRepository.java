package com.vistara.ads.auth;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface UserLoginActivityRepository extends JpaRepository<UserLoginActivity, String> {
    List<UserLoginActivity> findByUserIdOrderByLoginTimeDesc(String userId);
}
