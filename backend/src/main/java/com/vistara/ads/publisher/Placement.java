package com.vistara.ads.publisher;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "placements")
public class Placement {
    @Id
    private String id;

    @Column(name = "property_id", nullable = false)
    private String propertyId;

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private String format; // BANNER, NATIVE, INTERSTITIAL, REWARDED

    @Column(nullable = false)
    private int width;

    @Column(nullable = false)
    private int height;

    @Column(name = "floor_cpm_micros", nullable = false)
    private long floorCpmMicros;

    @Column(nullable = false)
    private String status; // ACTIVE, PAUSED

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Placement() {}

    public Placement(String id, String propertyId, String name, String format, int width, int height, long floorCpmMicros) {
        this.id = id;
        this.propertyId = propertyId;
        this.name = name;
        this.format = format;
        this.width = width;
        this.height = height;
        this.floorCpmMicros = floorCpmMicros;
        this.status = "ACTIVE";
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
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
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
