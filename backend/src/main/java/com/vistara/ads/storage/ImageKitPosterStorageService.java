package com.vistara.ads.storage;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestClient;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.time.Instant;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * ImageKit.io implementation of PosterStorageService.
 * Uploads advertiser posters directly to ImageKit CDN via the ImageKit Upload API v1.
 */
@Service
@ConditionalOnProperty(name = "vistara.storage.provider", havingValue = "imagekit")
public class ImageKitPosterStorageService implements PosterStorageService {

    private static final Logger log = LoggerFactory.getLogger(ImageKitPosterStorageService.class);

    private final String publicKey;
    private final String privateKey;
    private final String uploadUrl;
    private final String apiBaseUrl;
    private final String folder;
    private final RestClient restClient;

    public ImageKitPosterStorageService(
            @Value("${vistara.storage.imagekit.public-key:}") String publicKey,
            @Value("${vistara.storage.imagekit.private-key:}") String privateKey,
            @Value("${vistara.storage.imagekit.upload-url:https://upload.imagekit.io/api/v1/files/upload}") String uploadUrl,
            @Value("${vistara.storage.imagekit.api-base-url:https://api.imagekit.io/v1}") String apiBaseUrl,
            @Value("${vistara.storage.imagekit.folder:/vistara/advertiser_posters}") String folder) {
        this.publicKey = publicKey;
        this.privateKey = privateKey;
        this.uploadUrl = uploadUrl;
        this.apiBaseUrl = apiBaseUrl;
        this.folder = folder;
        this.restClient = RestClient.create();

        if (this.privateKey == null || this.privateKey.isBlank()) {
            log.warn("Vistara Ads: ImageKit storage enabled, but vistara.storage.imagekit.private-key is empty.");
        } else {
            log.info("Vistara Ads: Initialized ImageKit.io poster storage (folder: {})", this.folder);
        }
    }

    @Override
    public String storePoster(byte[] bytes, String originalFilename, String host, String scheme) throws IOException {
        if (privateKey == null || privateKey.isBlank()) {
            throw new IOException("ImageKit private key is not configured");
        }

        String ext = ".png";
        if (originalFilename != null && originalFilename.contains(".")) {
            ext = originalFilename.substring(originalFilename.lastIndexOf(".")).toLowerCase();
        }
        String filename = "poster_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;

        ByteArrayResource fileResource = new ByteArrayResource(bytes) {
            @Override
            public String getFilename() {
                return filename;
            }
        };

        MultiValueMap<String, Object> body = new LinkedMultiValueMap<>();
        body.add("file", fileResource);
        body.add("fileName", filename);
        body.add("folder", folder);
        body.add("useUniqueFileName", "true");

        try {
            @SuppressWarnings("unchecked")
            Map<String, Object> response = restClient.post()
                    .uri(uploadUrl)
                    .header(HttpHeaders.AUTHORIZATION, buildBasicAuthHeader())
                    .contentType(MediaType.MULTIPART_FORM_DATA)
                    .body(body)
                    .retrieve()
                    .body(Map.class);

            if (response == null || response.get("url") == null) {
                throw new IOException("ImageKit upload returned no URL");
            }

            String cdnUrl = response.get("url").toString();
            log.info("Vistara Ads: Uploaded poster {} to ImageKit CDN: {}", filename, cdnUrl);
            return cdnUrl;
        } catch (IOException e) {
            throw e;
        } catch (Exception e) {
            throw new IOException("ImageKit upload failed: " + e.getMessage(), e);
        }
    }

    @Override
    public Path getPosterPath(String filename) {
        // Posters are stored remotely on ImageKit CDN rather than local disk.
        return null;
    }

    @Override
    public boolean deletePoster(String filename) {
        if (privateKey == null || privateKey.isBlank() || filename == null || filename.isBlank()) {
            return false;
        }
        try {
            @SuppressWarnings("unchecked")
            List<Map<String, Object>> files = restClient.get()
                    .uri(apiBaseUrl + "/files?searchQuery=name=\"" + filename.replace("\"", "") + "\"")
                    .header(HttpHeaders.AUTHORIZATION, buildBasicAuthHeader())
                    .retrieve()
                    .body(List.class);

            if (files == null || files.isEmpty()) {
                return false;
            }
            Object fileIdObj = files.get(0).get("fileId");
            if (fileIdObj == null) {
                return false;
            }

            restClient.delete()
                    .uri(apiBaseUrl + "/files/" + fileIdObj)
                    .header(HttpHeaders.AUTHORIZATION, buildBasicAuthHeader())
                    .retrieve()
                    .toBodilessEntity();
            return true;
        } catch (Exception e) {
            log.error("Failed to delete poster {} from ImageKit", filename, e);
            return false;
        }
    }

    @Override
    public String getStorageType() {
        return "IMAGEKIT";
    }

    /**
     * Generates ImageKit client-side upload authentication parameters (token, expire, signature, publicKey).
     */
    public Map<String, Object> generateAuthParameters() {
        if (privateKey == null || privateKey.isBlank()) {
            throw new IllegalStateException("ImageKit private key is not configured");
        }
        String token = UUID.randomUUID().toString();
        long expire = Instant.now().getEpochSecond() + 1800; // 30 minutes
        String signature = computeHmacSha1(token + expire, privateKey);
        return Map.of(
                "token", token,
                "expire", expire,
                "signature", signature,
                "publicKey", publicKey != null ? publicKey : ""
        );
    }

    public String getFolder() {
        return folder;
    }

    private String buildBasicAuthHeader() {
        String credentials = privateKey + ":";
        return "Basic " + Base64.getEncoder().encodeToString(credentials.getBytes(StandardCharsets.UTF_8));
    }

    private static String computeHmacSha1(String data, String key) {
        try {
            Mac mac = Mac.getInstance("HmacSHA1");
            mac.init(new SecretKeySpec(key.getBytes(StandardCharsets.UTF_8), "HmacSHA1"));
            byte[] rawHmac = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(rawHmac.length * 2);
            for (byte b : rawHmac) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (Exception e) {
            throw new IllegalStateException("Failed to compute ImageKit HMAC-SHA1 signature", e);
        }
    }
}
