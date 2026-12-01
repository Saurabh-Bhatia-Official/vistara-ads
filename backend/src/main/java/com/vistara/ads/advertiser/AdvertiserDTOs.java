package com.vistara.ads.advertiser;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;

public class AdvertiserDTOs {

    public static class CreateCampaignRequest {
        @NotBlank
        private String name;

        @NotBlank
        private String pricingModel; // CPM, CPC

        @Positive
        private long bidMicros;

        @Positive
        private long dailyBudgetMicros;

        @Positive
        private long totalBudgetMicros;

        private String targetCountry;
        private String targetDevice;

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getPricingModel() { return pricingModel; }
        public void setPricingModel(String pricingModel) { this.pricingModel = pricingModel; }
        public long getBidMicros() { return bidMicros; }
        public void setBidMicros(long bidMicros) { this.bidMicros = bidMicros; }
        public long getDailyBudgetMicros() { return dailyBudgetMicros; }
        public void setDailyBudgetMicros(long dailyBudgetMicros) { this.dailyBudgetMicros = dailyBudgetMicros; }
        public long getTotalBudgetMicros() { return totalBudgetMicros; }
        public void setTotalBudgetMicros(long totalBudgetMicros) { this.totalBudgetMicros = totalBudgetMicros; }
        public String getTargetCountry() { return targetCountry; }
        public void setTargetCountry(String targetCountry) { this.targetCountry = targetCountry; }
        public String getTargetDevice() { return targetDevice; }
        public void setTargetDevice(String targetDevice) { this.targetDevice = targetDevice; }
    }

    public static class CreateCreativeRequest {
        @NotBlank
        private String campaignId;

        @NotBlank
        private String name;

        @NotBlank
        private String format; // BANNER, NATIVE, INTERSTITIAL

        private int width;
        private int height;
        private String imageUrl;
        private String title;
        private String description;

        @NotBlank
        private String landingUrl;

        public String getCampaignId() { return campaignId; }
        public void setCampaignId(String campaignId) { this.campaignId = campaignId; }
        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getFormat() { return format; }
        public void setFormat(String format) { this.format = format; }
        public int getWidth() { return width; }
        public void setWidth(int width) { this.width = width; }
        public int getHeight() { return height; }
        public void setHeight(int height) { this.height = height; }
        public String getImageUrl() { return imageUrl; }
        public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
        public String getTitle() { return title; }
        public void setTitle(String title) { this.title = title; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public String getLandingUrl() { return landingUrl; }
        public void setLandingUrl(String landingUrl) { this.landingUrl = landingUrl; }
    }

    public static class UpdateCreativeRequest {
        private String name;
        private String format;
        private int width;
        private int height;
        private String imageUrl;
        private String title;
        private String description;
        private String landingUrl;
        private String status; // PENDING_REVIEW, APPROVED, ACTIVE, PAUSED

        public String getName() { return name; }
        public void setName(String name) { this.name = name; }
        public String getFormat() { return format; }
        public void setFormat(String format) { this.format = format; }
        public int getWidth() { return width; }
        public void setWidth(int width) { this.width = width; }
        public int getHeight() { return height; }
        public void setHeight(int height) { this.height = height; }
        public String getImageUrl() { return imageUrl; }
        public void setImageUrl(String imageUrl) { this.imageUrl = imageUrl; }
        public String getTitle() { return title; }
        public void setTitle(String title) { this.title = title; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
        public String getLandingUrl() { return landingUrl; }
        public void setLandingUrl(String landingUrl) { this.landingUrl = landingUrl; }
        public String getStatus() { return status; }
        public void setStatus(String status) { this.status = status; }
    }

    public static class TopUpRequest {
        @Positive
        private long amountMicros;

        private String paymentMethod; // MANUAL_BANK_TRANSFER, UPI, CARD
        private String referenceNumber;

        public long getAmountMicros() { return amountMicros; }
        public void setAmountMicros(long amountMicros) { this.amountMicros = amountMicros; }
        public String getPaymentMethod() { return paymentMethod; }
        public void setPaymentMethod(String paymentMethod) { this.paymentMethod = paymentMethod; }
        public String getReferenceNumber() { return referenceNumber; }
        public void setReferenceNumber(String referenceNumber) { this.referenceNumber = referenceNumber; }
    }
}
