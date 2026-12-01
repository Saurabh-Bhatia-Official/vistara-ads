package com.vistara.ads.admin;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "categories")
public class Category {
    @Id
    private String id;

    @Column(nullable = false, unique = true)
    private String name;

    private String description;

    @Column(name = "is_prohibited", nullable = false)
    private boolean isProhibited;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    public Category() {}

    public Category(String id, String name, String description, boolean isProhibited) {
        this.id = id;
        this.name = name;
        this.description = description;
        this.isProhibited = isProhibited;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }
    public boolean isProhibited() { return isProhibited; }
    public void setProhibited(boolean prohibited) { isProhibited = prohibited; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
