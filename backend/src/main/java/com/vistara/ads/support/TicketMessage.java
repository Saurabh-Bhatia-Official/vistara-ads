package com.vistara.ads.support;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "ticket_messages")
public class TicketMessage {

    @Id
    private String id;

    @Column(nullable = false)
    private String ticketId;

    @Column(nullable = false)
    private String senderId;

    @Column(nullable = false)
    private String senderRole;

    @Column(nullable = false, length = 2000)
    private String message;

    private String attachmentUrl;

    @Column(nullable = false)
    private Instant createdAt;

    public TicketMessage() {}

    public TicketMessage(String id, String ticketId, String senderId, String senderRole, String message, String attachmentUrl) {
        this.id = id;
        this.ticketId = ticketId;
        this.senderId = senderId;
        this.senderRole = senderRole;
        this.message = message;
        this.attachmentUrl = attachmentUrl;
        this.createdAt = Instant.now();
    }

    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getTicketId() { return ticketId; }
    public void setTicketId(String ticketId) { this.ticketId = ticketId; }
    public String getSenderId() { return senderId; }
    public void setSenderId(String senderId) { this.senderId = senderId; }
    public String getSenderRole() { return senderRole; }
    public void setSenderRole(String senderRole) { this.senderRole = senderRole; }
    public String getMessage() { return message; }
    public void setMessage(String message) { this.message = message; }
    public String getAttachmentUrl() { return attachmentUrl; }
    public void setAttachmentUrl(String attachmentUrl) { this.attachmentUrl = attachmentUrl; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
}
