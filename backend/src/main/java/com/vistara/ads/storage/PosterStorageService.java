package com.vistara.ads.storage;

import java.io.IOException;
import java.nio.file.Path;

/**
 * Pluggable Storage Service interface for advertiser promotional posters and creative banners.
 *
 * Current Implementation: Local directory (uploads/advertiser_posters/).
 * Future Implementation: Seamless drop-in support for Cloud Storage (AWS S3, Google Cloud Storage, Azure Blob).
 */
public interface PosterStorageService {

    /**
     * Stores the poster binary data and returns the public accessible URL.
     *
     * @param bytes binary file payload
     * @param originalFilename original uploaded filename or extension
     * @param host server host (for constructing local URL)
     * @param scheme http or https
     * @return publicly accessible URL to display the poster
     * @throws IOException on I/O failure
     */
    String storePoster(byte[] bytes, String originalFilename, String host, String scheme) throws IOException;

    /**
     * Resolves the local file path if stored locally.
     *
     * @param filename stored filename
     * @return Path to file
     */
    Path getPosterPath(String filename);

    /**
     * Deletes a poster by filename.
     *
     * @param filename stored filename
     * @return true if deleted, false otherwise
     */
    boolean deletePoster(String filename);

    /**
     * Returns the active storage engine type (e.g. LOCAL, S3, GCS, AZURE_BLOB).
     */
    String getStorageType();
}
