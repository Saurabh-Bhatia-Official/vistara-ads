package com.vistara.ads.common;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * Resolves the public base URL for generated ad tags, tracking beacons, and conversion pixels,
 * honoring VISTARA_PUBLIC_BASE_URL or reverse-proxy X-Forwarded-* headers on Render/Vercel.
 */
@Component
public class RequestUrlUtils {

    private final String configuredPublicBaseUrl;

    public RequestUrlUtils(@Value("${vistara.public-base-url:}") String configuredPublicBaseUrl) {
        this.configuredPublicBaseUrl = configuredPublicBaseUrl != null
                ? configuredPublicBaseUrl.replaceAll("/+$", "")
                : "";
    }

    public String resolveBaseUrl(HttpServletRequest request) {
        if (!configuredPublicBaseUrl.isBlank()) {
            return configuredPublicBaseUrl;
        }
        if (request == null) {
            return "http://localhost:8088";
        }

        String scheme = request.getScheme();
        String serverName = request.getServerName();
        int port = request.getServerPort();

        boolean isDefaultPort = ("http".equalsIgnoreCase(scheme) && port == 80)
                || ("https".equalsIgnoreCase(scheme) && port == 443)
                || port <= 0;

        return isDefaultPort
                ? scheme + "://" + serverName
                : scheme + "://" + serverName + ":" + port;
    }
}
