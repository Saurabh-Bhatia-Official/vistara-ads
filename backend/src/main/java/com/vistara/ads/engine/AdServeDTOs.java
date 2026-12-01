package com.vistara.ads.engine;

import jakarta.validation.constraints.NotBlank;

public class AdServeDTOs {

    public static class AdRequestDto {
        @NotBlank
        private String placementId;
        private String originDomain;
        private int requestedWidth;
        private int requestedHeight;
        private String device;
        private String country;
        private String consentString;
        private String publisherToken;

        public String getPlacementId() { return placementId; }
        public void setPlacementId(String placementId) { this.placementId = placementId; }
        public String getOriginDomain() { return originDomain; }
        public void setOriginDomain(String originDomain) { this.originDomain = originDomain; }
        public int getRequestedWidth() { return requestedWidth; }
        public void setRequestedWidth(int requestedWidth) { this.requestedWidth = requestedWidth; }
        public int getRequestedHeight() { return requestedHeight; }
        public void setRequestedHeight(int requestedHeight) { this.requestedHeight = requestedHeight; }
        public String getDevice() { return device; }
        public void setDevice(String device) { this.device = device; }
        public String getCountry() { return country; }
        public void setCountry(String country) { this.country = country; }
        public String getConsentString() { return consentString; }
        public void setConsentString(String consentString) { this.consentString = consentString; }
        public String getPublisherToken() { return publisherToken; }
        public void setPublisherToken(String publisherToken) { this.publisherToken = publisherToken; }
    }

    public static class AdResponseDto {
        private String status; // FILLED, NO_FILL
        private String requestId;
        private String placementId;
        private CreativePayload creative;
        private String impressionUrl;
        private String clickUrl;
        private long expiry;

        public static AdResponseDto noFill(String requestId, String placementId) {
            AdResponseDto res = new AdResponseDto();
            res.status = "NO_FILL";
            res.requestId = requestId;
            res.placementId = placementId;
            return res;
        }

        public static AdResponseDto filled(
                String requestId, String placementId, CreativePayload creative,
                String impressionUrl, String clickUrl, long expiry) {
            AdResponseDto res = new AdResponseDto();
            res.status = "FILLED";
            res.requestId = requestId;
            res.placementId = placementId;
            res.creative = creative;
            res.impressionUrl = impressionUrl;
            res.clickUrl = clickUrl;
            res.expiry = expiry;
            return res;
        }

        public String getStatus() { return status; }
        public String getRequestId() { return requestId; }
        public String getPlacementId() { return placementId; }
        public CreativePayload getCreative() { return creative; }
        public String getImpressionUrl() { return impressionUrl; }
        public String getClickUrl() { return clickUrl; }
        public long getExpiry() { return expiry; }
    }

    public static class CreativePayload {
        private String creativeId;
        private String campaignId;
        private String title;
        private String description;
        private String imageUrl;
        private String landingUrl;
        private int width;
        private int height;
        private String format;
        private String html;

        public CreativePayload(
                String creativeId, String campaignId, String title, String description,
                String imageUrl, String landingUrl, int width, int height, String format, String html) {
            this.creativeId = creativeId;
            this.campaignId = campaignId;
            this.title = title;
            this.description = description;
            this.imageUrl = imageUrl;
            this.landingUrl = landingUrl;
            this.width = width;
            this.height = height;
            this.format = format;
            this.html = html;
        }

        public String getCreativeId() { return creativeId; }
        public String getCampaignId() { return campaignId; }
        public String getTitle() { return title; }
        public String getDescription() { return description; }
        public String getImageUrl() { return imageUrl; }
        public String getLandingUrl() { return landingUrl; }
        public int getWidth() { return width; }
        public int getHeight() { return height; }
        public String getFormat() { return format; }
        public String getHtml() { return html; }
    }
}
