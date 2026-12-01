package com.vistara.ads.support;

import com.vistara.ads.common.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/support")
@Tag(name = "Support & Disputes", description = "Publisher and advertiser customer support ticketing")
public class SupportController {

    private final SupportTicketRepository ticketRepository;
    private final TicketMessageRepository messageRepository;

    public SupportController(SupportTicketRepository ticketRepository, TicketMessageRepository messageRepository) {
        this.ticketRepository = ticketRepository;
        this.messageRepository = messageRepository;
    }

    @GetMapping("/tickets")
    @Operation(summary = "List tickets for authenticated user (or all tickets for Super Admin)")
    public ResponseEntity<ApiResponse<List<SupportTicket>>> getTickets(Authentication auth) {
        String userId = (String) auth.getPrincipal();
        boolean isAdmin = auth.getAuthorities().stream().anyMatch(a -> a.getAuthority().equals("ROLE_SUPER_ADMIN"));

        List<SupportTicket> list = isAdmin
                ? ticketRepository.findAllByOrderByUpdatedAtDesc()
                : ticketRepository.findByUserIdOrderByUpdatedAtDesc(userId);

        return ResponseEntity.ok(ApiResponse.ok(list));
    }

    @PostMapping("/tickets")
    @Operation(summary = "Create a new support ticket")
    public ResponseEntity<ApiResponse<SupportTicket>> createTicket(
            Authentication auth, @RequestBody Map<String, String> body) {
        String userId = (String) auth.getPrincipal();
        String role = auth.getAuthorities().stream().findFirst().map(Object::toString).orElse("ROLE_PUBLISHER");

        String subject = body.getOrDefault("subject", "General Inquiry");
        String category = body.getOrDefault("category", "GENERAL");
        String priority = body.getOrDefault("priority", "MEDIUM");
        String initialMessage = body.getOrDefault("message", "");

        String ticketId = "tkt_" + UUID.randomUUID().toString().substring(0, 16);
        SupportTicket ticket = new SupportTicket(ticketId, userId, role, subject, category, priority);
        ticketRepository.save(ticket);

        if (!initialMessage.isBlank()) {
            String msgId = "msg_" + UUID.randomUUID().toString().substring(0, 16);
            TicketMessage msg = new TicketMessage(msgId, ticketId, userId, role, initialMessage, null);
            messageRepository.save(msg);
        }

        return ResponseEntity.ok(ApiResponse.ok("Support ticket created", ticket));
    }

    @GetMapping("/tickets/{id}/messages")
    @Operation(summary = "List message conversation for a ticket")
    public ResponseEntity<ApiResponse<List<TicketMessage>>> getTicketMessages(@PathVariable("id") String ticketId) {
        return ResponseEntity.ok(ApiResponse.ok(messageRepository.findByTicketIdOrderByCreatedAtAsc(ticketId)));
    }

    @PostMapping("/tickets/{id}/reply")
    @Operation(summary = "Add a reply to a support ticket")
    public ResponseEntity<ApiResponse<TicketMessage>> replyTicket(
            Authentication auth, @PathVariable("id") String ticketId, @RequestBody Map<String, String> body) {
        String userId = (String) auth.getPrincipal();
        String role = auth.getAuthorities().stream().findFirst().map(Object::toString).orElse("USER");
        String text = body.getOrDefault("message", "");

        if (text.isBlank()) {
            return ResponseEntity.badRequest().body(ApiResponse.error("Message content cannot be blank"));
        }

        SupportTicket ticket = ticketRepository.findById(ticketId).orElse(null);
        if (ticket != null) {
            ticket.setUpdatedAt(Instant.now());
            if (role.contains("SUPER_ADMIN") && "OPEN".equals(ticket.getStatus())) {
                ticket.setStatus("IN_PROGRESS");
            }
            ticketRepository.save(ticket);
        }

        String msgId = "msg_" + UUID.randomUUID().toString().substring(0, 16);
        TicketMessage message = new TicketMessage(msgId, ticketId, userId, role, text, body.get("attachmentUrl"));
        messageRepository.save(message);

        return ResponseEntity.ok(ApiResponse.ok("Reply sent", message));
    }

    @PostMapping("/tickets/{id}/status")
    @Operation(summary = "Update support ticket status")
    public ResponseEntity<ApiResponse<SupportTicket>> updateStatus(
            @PathVariable("id") String ticketId, @RequestParam("status") String status) {
        SupportTicket ticket = ticketRepository.findById(ticketId).orElse(null);
        if (ticket == null) {
            return ResponseEntity.notFound().build();
        }
        ticket.setStatus(status);
        ticket.setUpdatedAt(Instant.now());
        return ResponseEntity.ok(ApiResponse.ok("Status updated", ticketRepository.save(ticket)));
    }
}
