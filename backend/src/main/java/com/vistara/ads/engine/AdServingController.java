package com.vistara.ads.engine;

import com.vistara.ads.common.ApiResponse;
import com.vistara.ads.common.RequestUrlUtils;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/serve/v1")
@Tag(name = "Ad Serving", description = "Low-latency public ad serving endpoints")
public class AdServingController {

    private final AdServingEngineService engineService;
    private final RequestUrlUtils requestUrlUtils;

    public AdServingController(AdServingEngineService engineService, RequestUrlUtils requestUrlUtils) {
        this.engineService = engineService;
        this.requestUrlUtils = requestUrlUtils;
    }

    @PostMapping("/ad")
    @Operation(summary = "Request an advertisement for a placement slot")
    public ResponseEntity<ApiResponse<AdServeDTOs.AdResponseDto>> requestAdPost(
            @RequestBody AdServeDTOs.AdRequestDto req,
            HttpServletRequest request) {
        return handleRequest(req, request);
    }

    @GetMapping("/ad")
    @Operation(summary = "GET endpoint for tag-based ad requests")
    public ResponseEntity<ApiResponse<AdServeDTOs.AdResponseDto>> requestAdGet(
            @RequestParam("placementId") String placementId,
            @RequestParam(value = "width", defaultValue = "300") int width,
            @RequestParam(value = "height", defaultValue = "250") int height,
            @RequestParam(value = "domain", required = false) String domain,
            @RequestParam(value = "country", required = false) String country,
            @RequestParam(value = "device", required = false) String device,
            @RequestParam(value = "publisherToken", required = false) String publisherToken,
            HttpServletRequest request) {
        AdServeDTOs.AdRequestDto req = new AdServeDTOs.AdRequestDto();
        req.setPlacementId(placementId);
        req.setRequestedWidth(width);
        req.setRequestedHeight(height);
        req.setOriginDomain(domain);
        req.setCountry(country);
        req.setDevice(device);
        req.setPublisherToken(publisherToken != null ? publisherToken : request.getHeader("X-Publisher-Token"));
        return handleRequest(req, request);
    }

    @GetMapping(value = "/ad/frame", produces = "text/html;charset=UTF-8")
    @Operation(summary = "Direct IFRAME embed endpoint returning full ready-to-render ad HTML document")
    public ResponseEntity<String> requestAdFrame(
            @RequestParam("placementId") String placementId,
            @RequestParam(value = "width", defaultValue = "300") int width,
            @RequestParam(value = "height", defaultValue = "250") int height,
            @RequestParam(value = "domain", required = false) String domain,
            @RequestParam(value = "publisherToken", required = false) String publisherToken,
            @RequestParam(value = "duration", required = false) Integer durationSec,
            @RequestParam(value = "refresh", required = false) Integer refreshSec,
            HttpServletRequest request) {
        AdServeDTOs.AdRequestDto req = new AdServeDTOs.AdRequestDto();
        req.setPlacementId(placementId);
        req.setRequestedWidth(width);
        req.setRequestedHeight(height);
        req.setOriginDomain(domain);
        req.setPublisherToken(publisherToken != null ? publisherToken : request.getHeader("X-Publisher-Token"));

        String clientIp = request.getRemoteAddr();
        String userAgent = request.getHeader("User-Agent");
        String host = requestUrlUtils.resolveBaseUrl(request);
        AdServeDTOs.AdResponseDto ad = engineService.serveAd(req, clientIp, userAgent, host);

        int rotateSec = (durationSec != null && durationSec > 0) ? durationSec : (refreshSec != null && refreshSec > 0 ? refreshSec : 0);
        String rotationScript = "";
        if (rotateSec > 0) {
            rotationScript = String.format(
                    "<script>\n" +
                    "(function(){\n" +
                    "  var sec = %d;\n" +
                    "  if (sec > 0) {\n" +
                    "    var isHovered = false;\n" +
                    "    window.addEventListener('mouseenter', function(){ isHovered = true; });\n" +
                    "    window.addEventListener('mouseleave', function(){ isHovered = false; });\n" +
                    "    setInterval(function(){\n" +
                    "      if (!isHovered && document.visibilityState !== 'hidden') {\n" +
                    "        window.location.reload();\n" +
                    "      }\n" +
                    "    }, sec * 1000);\n" +
                    "  }\n" +
                    "})();\n" +
                    "</script>",
                    rotateSec
            );
        }

        if (!"FILLED".equals(ad.getStatus()) || ad.getCreative() == null) {
            if (placementId != null && placementId.contains("demo")) {
                String fallbackDoc = "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><base target=\"_blank\">" +
                        "<style>body,html{margin:0;padding:0;width:100%;height:100%;overflow:hidden;font-family:system-ui,-apple-system,sans-serif;}</style>" +
                        "</head><body style=\"background:#ffffff;margin:0;padding:0;\">" +
                        "<div style=\"width:100%;height:100%;box-sizing:border-box;border:1px solid #e0e0e0;border-radius:6px;overflow:hidden;position:relative;background:#ffffff;display:flex;flex-direction:column;\">" +
                        "  <a href=\"https://example.com/apex-sneakers\" target=\"_blank\" rel=\"noopener\" style=\"text-decoration:none;color:inherit;display:flex;flex-direction:column;height:100%;\">" +
                        "    <div style=\"width:100%;height:60%;background:linear-gradient(135deg, #1e40af, #2563eb);display:flex;align-items:center;justify-content:center;color:#ffffff;font-weight:bold;font-size:18px;\">Apex Ultra Sport</div>" +
                        "    <div style=\"padding:8px 10px;flex:1;display:flex;flex-direction:column;justify-content:space-between;\">" +
                        "      <div>" +
                        "        <div style=\"font-size:13px;font-weight:bold;color:#0f172a;\">Apex Ultra Sneakers Box (300x250)</div>" +
                        "        <div style=\"font-size:11px;color:#64748b;\">Zero-JS Sandboxed &lt;iframe&gt; Embed • Floor ₹10</div>" +
                        "      </div>" +
                        "      <div style=\"display:flex;justify-content:space-between;align-items:center;\">" +
                        "        <span style=\"font-size:9px;color:#94a3b8;\">Ads by Vistara</span>" +
                        "        <span style=\"background:#2563eb;color:#ffffff;font-size:10px;font-weight:bold;padding:4px 10px;border-radius:4px;\">Shop Now</span>" +
                        "      </div>" +
                        "    </div>" +
                        "  </a>" +
                        "</div>" +
                        rotationScript +
                        "</body></html>";
                return ResponseEntity.ok(fallbackDoc);
            }
            String emptyDoc = "<!DOCTYPE html><html><body style=\"margin:0;padding:0;background:transparent;\">" + rotationScript + "</body></html>";
            return ResponseEntity.ok(emptyDoc);
        }

        String fullHtml = String.format(
                "<!DOCTYPE html><html><head><meta charset=\"utf-8\"><base target=\"_blank\">" +
                "<style>body,html{margin:0;padding:0;width:100%%;height:100%%;overflow:hidden;}</style>" +
                "</head><body>%s" +
                "<img src=\"%s\" width=\"1\" height=\"1\" style=\"display:none;\"/>" +
                "%s" +
                "</body></html>",
                ad.getCreative().getHtml(),
                ad.getImpressionUrl(),
                rotationScript
        );

        return ResponseEntity.ok(fullHtml);
    }

    private ResponseEntity<ApiResponse<AdServeDTOs.AdResponseDto>> handleRequest(
            AdServeDTOs.AdRequestDto req, HttpServletRequest request) {
        String clientIp = request.getRemoteAddr();
        String userAgent = request.getHeader("User-Agent");
        String origin = request.getHeader("Origin");
        if (req.getOriginDomain() == null && origin != null) {
            req.setOriginDomain(origin);
        }
        if (req.getPublisherToken() == null) {
            req.setPublisherToken(request.getHeader("X-Publisher-Token"));
        }

        String host = requestUrlUtils.resolveBaseUrl(request);
        AdServeDTOs.AdResponseDto ad = engineService.serveAd(req, clientIp, userAgent, host);

        return ResponseEntity.ok(ApiResponse.ok("Ad served", ad));
    }
}
