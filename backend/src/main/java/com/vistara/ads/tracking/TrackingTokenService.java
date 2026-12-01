package com.vistara.ads.tracking;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Base64;

@Service
public class TrackingTokenService {

    private final String secret;
    private final long validitySeconds;

    public TrackingTokenService(
            @Value("${vistara.security.hmac.secret:VistaraAdsSuperSecureHmacSecretKeyForTokenSigning2026!}") String secret,
            @Value("${vistara.security.hmac.token-validity-seconds:1800}") long validitySeconds) {
        this.secret = secret;
        this.validitySeconds = validitySeconds;
    }

    public String generateToken(String requestId, String placementId, String campaignId, String creativeId, long bidMicros, String pricingModel) {
        long timestamp = System.currentTimeMillis() / 1000L;
        String payload = String.format("%s|%s|%s|%s|%d|%s|%d",
                requestId, placementId, campaignId, creativeId, bidMicros, pricingModel, timestamp);

        String signature = hmacSha256(payload, secret);
        String full = payload + "|" + signature;
        return Base64.getUrlEncoder().withoutPadding().encodeToString(full.getBytes(StandardCharsets.UTF_8));
    }

    public TokenPayload verifyToken(String tokenStr) {
        try {
            byte[] decoded = Base64.getUrlDecoder().decode(tokenStr);
            String full = new String(decoded, StandardCharsets.UTF_8);
            String[] parts = full.split("\\|");
            if (parts.length != 8) {
                throw new IllegalArgumentException("Malformed token format");
            }

            String requestId = parts[0];
            String placementId = parts[1];
            String campaignId = parts[2];
            String creativeId = parts[3];
            long bidMicros = Long.parseLong(parts[4]);
            String pricingModel = parts[5];
            long timestamp = Long.parseLong(parts[6]);
            String expectedSig = parts[7];

            String payload = String.format("%s|%s|%s|%s|%d|%s|%d",
                    requestId, placementId, campaignId, creativeId, bidMicros, pricingModel, timestamp);
            String actualSig = hmacSha256(payload, secret);

            if (!MessageDigest.isEqual(expectedSig.getBytes(StandardCharsets.UTF_8), actualSig.getBytes(StandardCharsets.UTF_8))) {
                throw new SecurityException("Invalid token signature");
            }

            long now = System.currentTimeMillis() / 1000L;
            if (now - timestamp > validitySeconds) {
                throw new IllegalStateException("Token expired");
            }

            return new TokenPayload(requestId, placementId, campaignId, creativeId, bidMicros, pricingModel, timestamp);
        } catch (Exception e) {
            throw new IllegalArgumentException("Token verification failed: " + e.getMessage(), e);
        }
    }

    private String hmacSha256(String data, String key) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            mac.init(new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA256"));
            byte[] rawHmac = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            return Base64.getUrlEncoder().withoutPadding().encodeToString(rawHmac);
        } catch (Exception e) {
            throw new RuntimeException("HMAC computation error", e);
        }
    }

    public static class TokenPayload {
        public final String requestId;
        public final String placementId;
        public final String campaignId;
        public final String creativeId;
        public final long bidMicros;
        public final String pricingModel;
        public final long timestamp;

        public TokenPayload(String requestId, String placementId, String campaignId, String creativeId, long bidMicros, String pricingModel, long timestamp) {
            this.requestId = requestId;
            this.placementId = placementId;
            this.campaignId = campaignId;
            this.creativeId = creativeId;
            this.bidMicros = bidMicros;
            this.pricingModel = pricingModel;
            this.timestamp = timestamp;
        }
    }
}
