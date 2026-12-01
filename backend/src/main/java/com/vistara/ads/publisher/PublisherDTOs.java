package com.vistara.ads.publisher;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

public class PublisherDTOs {

    public static class CreatePropertyRequest {
        @NotBlank
        private String name;

        @NotBlank
        private String type; // WEBSITE, APP

        @NotBlank
        private String domainOrBundle;

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getType() { return type; }
        public void setType(String type) { this.type = type; }
        public String getDomainOrBundle() { return domainOrBundle; }
        public void setDomainOrBundle(String domainOrBundle) { this.domainOrBundle = domainOrBundle; }
    }

    public static class CreatePlacementRequest {
        @NotBlank
        private String propertyId;

        @NotBlank
        private String name;

        @NotBlank
        private String format; // BANNER, NATIVE, INTERSTITIAL, REWARDED

        private int width;
        private int height;

        @PositiveOrZero
        private long floorCpmMicros;

        public String getPropertyId() { return propertyId; }
        public void setPropertyId(String propertyId) { this.propertyId = propertyId; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getFormat() { return format; }
        public void setFormat(String format) { this.format = format; }
        public int getWidth() { return width; }
        public void setWidth(int width) { this.width = width; }
        public int getHeight() { return height; }
        public void setHeight(int height) { this.height = height; }
        public long getFloorCpmMicros() { return floorCpmMicros; }
        public void setFloorCpmMicros(long floorCpmMicros) { this.floorCpmMicros = floorCpmMicros; }
    }

    public static class PlacementCodeResponse {
        private String placementId;
        private String publisherApiToken;
        private String jsTagSnippet;
        private String directHtmlSnippet;
        private String flutterSdkSnippet;
        private String restCurlSnippet;

        public PlacementCodeResponse(String placementId, String publisherApiToken, String jsTagSnippet, String directHtmlSnippet, String flutterSdkSnippet, String restCurlSnippet) {
            this.placementId = placementId;
            this.publisherApiToken = publisherApiToken;
            this.jsTagSnippet = jsTagSnippet;
            this.directHtmlSnippet = directHtmlSnippet;
            this.flutterSdkSnippet = flutterSdkSnippet;
            this.restCurlSnippet = restCurlSnippet;
        }

        public String getPlacementId() { return placementId; }
        public String getPublisherApiToken() { return publisherApiToken; }
        public String getJsTagSnippet() { return jsTagSnippet; }
        public String getDirectHtmlSnippet() { return directHtmlSnippet; }
        public String getFlutterSdkSnippet() { return flutterSdkSnippet; }
        public String getRestCurlSnippet() { return restCurlSnippet; }
    }

    public static class ApiTokenResponse {
        private String apiToken;
        private String publisherId;
        private String companyName;
        private String createdAt;

        public ApiTokenResponse() {}

        public ApiTokenResponse(String apiToken, String publisherId, String companyName, String createdAt) {
            this.apiToken = apiToken;
            this.publisherId = publisherId;
            this.companyName = companyName;
            this.createdAt = createdAt;
        }

        public String getApiToken() { return apiToken; }
        public void setApiToken(String apiToken) { this.apiToken = apiToken; }
        public String getPublisherId() { return publisherId; }
        public void setPublisherId(String publisherId) { this.publisherId = publisherId; }
        public String getCompanyName() { return companyName; }
        public void setCompanyName(String companyName) { this.companyName = companyName; }
        public String getCreatedAt() { return createdAt; }
        public void setCreatedAt(String createdAt) { this.createdAt = createdAt; }
    }
}
