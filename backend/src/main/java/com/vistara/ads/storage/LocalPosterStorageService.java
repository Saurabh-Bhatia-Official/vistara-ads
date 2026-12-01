package com.vistara.ads.storage;

import jakarta.annotation.PostConstruct;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.UUID;

/**
 * Local filesystem implementation of PosterStorageService.
 * Stores all uploaded advertiser posters in a dedicated folder (default: uploads/advertiser_posters/).
 *
 * To switch to Cloud Storage (AWS S3, GCS, Azure Blob) in production:
 * 1. Implement PosterStorageService (e.g. S3PosterStorageService).
 * 2. Configure credentials in application.yml or environment variables.
 */
@Service
@ConditionalOnProperty(name = "vistara.storage.provider", havingValue = "local", matchIfMissing = true)
public class LocalPosterStorageService implements PosterStorageService {

    private static final Logger log = LoggerFactory.getLogger(LocalPosterStorageService.class);

    @Value("${vistara.storage.posters-dir:uploads/advertiser_posters}")
    private String postersDirConfig;

    private Path postersDirPath;

    @PostConstruct
    public void init() {
        this.postersDirPath = Paths.get(postersDirConfig).toAbsolutePath().normalize();
        try {
            if (!Files.exists(postersDirPath)) {
                Files.createDirectories(postersDirPath);
                log.info("Vistara Ads: Initialized local advertiser posters folder at: {}", postersDirPath);
            } else {
                log.info("Vistara Ads: Advertiser posters folder ready at: {}", postersDirPath);
            }
        } catch (IOException e) {
            log.error("Vistara Ads: Failed to create advertiser posters directory at {}", postersDirPath, e);
        }
    }

    @Override
    public String storePoster(byte[] bytes, String originalFilename, String host, String scheme) throws IOException {
        if (postersDirPath == null) {
            init();
        }
        if (!Files.exists(postersDirPath)) {
            Files.createDirectories(postersDirPath);
        }

        String ext = ".png";
        if (originalFilename != null && originalFilename.contains(".")) {
            ext = originalFilename.substring(originalFilename.lastIndexOf(".")).toLowerCase();
        }

        String filename = "poster_" + System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;
        Path targetFile = postersDirPath.resolve(filename);
        Files.write(targetFile, bytes);

        String effectiveHost = (host != null && !host.isBlank()) ? host : "localhost:8088";
        String effectiveScheme = (scheme != null && !scheme.isBlank()) ? scheme : "http";

        return effectiveScheme + "://" + effectiveHost + "/uploads/advertiser_posters/" + filename;
    }

    @Override
    public Path getPosterPath(String filename) {
        if (postersDirPath == null) init();
        return postersDirPath.resolve(filename).normalize();
    }

    @Override
    public boolean deletePoster(String filename) {
        try {
            if (postersDirPath == null) init();
            Path target = postersDirPath.resolve(filename).normalize();
            if (target.startsWith(postersDirPath) && Files.exists(target)) {
                return Files.deleteIfExists(target);
            }
        } catch (IOException e) {
            log.error("Failed to delete poster {}", filename, e);
        }
        return false;
    }

    @Override
    public String getStorageType() {
        return "LOCAL_FOLDER";
    }

    public Path getPostersDirPath() {
        return postersDirPath;
    }
}
