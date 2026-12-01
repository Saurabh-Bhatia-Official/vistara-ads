package com.vistara.ads.auth;

import com.vistara.ads.advertiser.Advertiser;
import com.vistara.ads.advertiser.AdvertiserRepository;
import com.vistara.ads.publisher.Publisher;
import com.vistara.ads.publisher.PublisherRepository;
import jakarta.annotation.PostConstruct;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class AuthService {

    private final UserRepository userRepository;
    private final PublisherRepository publisherRepository;
    private final AdvertiserRepository advertiserRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtUtils jwtUtils;
    private final UserLoginActivityRepository loginActivityRepository;
    private final PasswordResetTokenRepository passwordResetTokenRepository;

    public AuthService(
            UserRepository userRepository,
            PublisherRepository publisherRepository,
            AdvertiserRepository advertiserRepository,
            PasswordEncoder passwordEncoder,
            JwtUtils jwtUtils,
            UserLoginActivityRepository loginActivityRepository,
            PasswordResetTokenRepository passwordResetTokenRepository) {
        this.userRepository = userRepository;
        this.publisherRepository = publisherRepository;
        this.advertiserRepository = advertiserRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtUtils = jwtUtils;
        this.loginActivityRepository = loginActivityRepository;
        this.passwordResetTokenRepository = passwordResetTokenRepository;
    }

    @Transactional
    public AuthDTOs.AuthResponse register(AuthDTOs.RegisterRequest req) {
        if (userRepository.existsByEmail(req.getEmail())) {
            throw new IllegalArgumentException("User with email " + req.getEmail() + " already exists");
        }

        String userId = "usr_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        User user = new User(
                userId,
                req.getEmail(),
                passwordEncoder.encode(req.getPassword()),
                req.getFullName(),
                req.getRole(),
                "ACTIVE"
        );
        userRepository.save(user);

        String pubId = null;
        String advId = null;
        if (req.getRole() == Role.ROLE_PUBLISHER) {
            pubId = "pub_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
            Publisher publisher = new Publisher(pubId, userId, req.getCompanyName());
            publisherRepository.save(publisher);
        } else if (req.getRole() == Role.ROLE_ADVERTISER) {
            advId = "adv_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
            Advertiser advertiser = new Advertiser(advId, userId, req.getCompanyName());
            advertiserRepository.save(advertiser);
        }

        String token = jwtUtils.generateToken(user.getId(), user.getEmail(), user.getRole());
        return new AuthDTOs.AuthResponse(token, user.getId(), user.getEmail(), user.getFullName(), user.getRole(), advId, pubId);
    }

    public AuthDTOs.AuthResponse login(AuthDTOs.LoginRequest req) {
        User user = userRepository.findByEmail(req.getEmail())
                .orElseThrow(() -> new IllegalArgumentException("Invalid email or password"));

        if (!passwordEncoder.matches(req.getPassword(), user.getPasswordHash())) {
            throw new IllegalArgumentException("Invalid email or password");
        }

        if (!"ACTIVE".equals(user.getStatus())) {
            throw new IllegalStateException("Account is " + user.getStatus());
        }

        String token = jwtUtils.generateToken(user.getId(), user.getEmail(), user.getRole());
        
        // Record login activity
        try {
            loginActivityRepository.save(new UserLoginActivity(user.getId(), "127.0.0.1", "Vistara Ads Web/Desktop", "Desktop", "India"));
        } catch (Exception ignored) {}

        String advertiserId = null;
        String publisherId = null;
        if (user.getRole() == Role.ROLE_ADVERTISER) {
            advertiserId = advertiserRepository.findByUserId(user.getId())
                    .map(Advertiser::getId).orElse(null);
        } else if (user.getRole() == Role.ROLE_PUBLISHER) {
            publisherId = publisherRepository.findByUserId(user.getId())
                    .map(Publisher::getId).orElse(null);
        }

        return new AuthDTOs.AuthResponse(token, user.getId(), user.getEmail(), user.getFullName(), user.getRole(), advertiserId, publisherId);
    }

    @Transactional
    public String forgotPassword(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalArgumentException("No user found with email " + email));

        String token = UUID.randomUUID().toString().replace("-", "");
        PasswordResetToken prt = new PasswordResetToken(user.getId(), token, java.time.Instant.now().plus(java.time.Duration.ofHours(2)));
        passwordResetTokenRepository.save(prt);
        return token;
    }

    @Transactional
    public void resetPassword(String token, String newPassword) {
        PasswordResetToken prt = passwordResetTokenRepository.findByToken(token)
                .orElseThrow(() -> new IllegalArgumentException("Invalid or expired password reset token"));

        if (prt.getExpiresAt().isBefore(java.time.Instant.now()) || prt.getUsedAt() != null) {
            throw new IllegalArgumentException("Password reset token is expired or already used");
        }

        User user = userRepository.findById(prt.getUserId())
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        user.setPasswordHash(passwordEncoder.encode(newPassword));
        user.setUpdatedAt(java.time.Instant.now());
        userRepository.save(user);

        prt.setUsedAt(java.time.Instant.now());
        passwordResetTokenRepository.save(prt);
    }

    public java.util.List<UserLoginActivity> getUserLoginActivity(String userId) {
        return loginActivityRepository.findByUserIdOrderByLoginTimeDesc(userId);
    }

    @Transactional
    public void updateTwoFactor(String userId, boolean enabled) {
        User user = getUserById(userId);
        user.setTwoFactorEnabled(enabled);
        if (enabled && user.getTwoFactorSecret() == null) {
            user.setTwoFactorSecret(UUID.randomUUID().toString().replace("-", "").substring(0, 16).toUpperCase());
        }
        user.setUpdatedAt(java.time.Instant.now());
        userRepository.save(user);
    }

    @Transactional
    public User updateProfile(String userId, String fullName, String mobileNumber) {
        User user = getUserById(userId);
        if (fullName != null && !fullName.trim().isEmpty()) {
            user.setFullName(fullName.trim());
        }
        if (mobileNumber != null) {
            user.setMobileNumber(mobileNumber.trim());
            user.setMobileVerified(true);
        }
        user.setUpdatedAt(java.time.Instant.now());
        return userRepository.save(user);
    }

    public User getUserById(String userId) {
        return userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found: " + userId));
    }
}
