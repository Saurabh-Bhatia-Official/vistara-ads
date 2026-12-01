package com.vistara.ads.tracking;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "conversions")
public class Conversion {
    @Id
    private String id;

    @Column(name = "click_id")
    private String clickId;

    @Column(name = "campaign_id", nullable = false)
    private String campaignId;

    @Column(name = "action_name", nullable = false)
    private String actionName;

    @Column(name = "value_micros", nullable = false)
    private long valueMicros;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Conversion() {}

    public Conversion(String id, String clickId, String campaignId, String actionName, long valueMicros) {
        this.id = id;
        this.clickId = clickId;
        this.campaignId = campaignId;
        this.actionName = actionName;
        this.valueMicros = valueMicros;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getClickId() { return clickId; }
    public void setClickId(String clickId) { this.clickId = clickId; }
    public String getCampaignId() { return campaignId; }
    public void setCampaignId(String campaignId) { this.campaignId = campaignId; }
    public String getActionName() { return actionName; }
    public void setActionName(String actionName) { this.actionName = actionName; }
    public long getValueMicros() { return valueMicros; }
    public void setValueMicros(long valueMicros) { this.valueMicros = valueMicros; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
