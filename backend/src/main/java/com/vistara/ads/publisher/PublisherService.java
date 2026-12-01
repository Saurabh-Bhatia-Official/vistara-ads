package com.vistara.ads.publisher;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

@Service
public class PublisherService {

    private final PublisherRepository publisherRepository;
    private final PropertyRepository propertyRepository;
    private final PlacementRepository placementRepository;

    public PublisherService(
            PublisherRepository publisherRepository,
            PropertyRepository propertyRepository,
            PlacementRepository placementRepository) {
        this.publisherRepository = publisherRepository;
        this.propertyRepository = propertyRepository;
        this.placementRepository = placementRepository;
    }

    public Publisher getPublisherByUserId(String userId) {
        return publisherRepository.findByUserId(userId)
                .orElseThrow(() -> new IllegalArgumentException("Publisher profile not found for user: " + userId));
    }

    @Transactional
    public Property createProperty(String publisherId, PublisherDTOs.CreatePropertyRequest req) {
        String propId = "prop_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        Property property = new Property(propId, publisherId, req.getName(), req.getType(), req.getDomainOrBundle());
        return propertyRepository.save(property);
    }

    @Transactional
    public Property verifyProperty(String propertyId, String method) {
        Property property = propertyRepository.findById(propertyId)
                .orElseThrow(() -> new IllegalArgumentException("Property not found: " + propertyId));
        property.setVerificationStatus("VERIFIED");
        property.setVerificationMethod(method != null ? method : "DNS_TXT");
        return propertyRepository.save(property);
    }

    public List<Property> getProperties(String publisherId) {
        return propertyRepository.findByPublisherId(publisherId);
    }

    @Transactional
    public Placement createPlacement(String publisherId, PublisherDTOs.CreatePlacementRequest req) {
        Property property = propertyRepository.findById(req.getPropertyId())
                .orElseThrow(() -> new IllegalArgumentException("Property not found: " + req.getPropertyId()));

        if (!property.getPublisherId().equals(publisherId)) {
            throw new IllegalArgumentException("Unauthorized property access");
        }

        String plcId = "plc_" + UUID.randomUUID().toString().replace("-", "").substring(0, 16);
        int w = req.getWidth() > 0 ? req.getWidth() : 300;
        int h = req.getHeight() > 0 ? req.getHeight() : 250;
        Placement placement = new Placement(plcId, property.getId(), req.getName(), req.getFormat(), w, h, req.getFloorCpmMicros());
        return placementRepository.save(placement);
    }

    public List<Placement> getPlacements(String propertyId) {
        return placementRepository.findByPropertyId(propertyId);
    }

    public List<Placement> getAllPlacementsForPublisher(String publisherId) {
        List<Property> properties = propertyRepository.findByPublisherId(publisherId);
        if (properties.isEmpty()) {
            return List.of();
        }
        List<String> propIds = properties.stream().map(Property::getId).toList();
        return placementRepository.findByPropertyIdIn(propIds);
    }

    public Placement getPlacementById(String placementId) {
        return placementRepository.findById(placementId)
                .orElseThrow(() -> new IllegalArgumentException("Placement not found: " + placementId));
    }

    public PublisherDTOs.PlacementCodeResponse getPlacementCode(String placementId, String hostUrl) {
        Placement placement = getPlacementById(placementId);
        String baseUrl = (hostUrl != null && !hostUrl.isBlank()) ? hostUrl : "http://localhost:8088";

        // Retrieve publisher API token for authenticated tag embedding
        String apiToken = "vst_pub_demo_9a4f210d7e6c43b8a1f50e82";
        Property property = propertyRepository.findById(placement.getPropertyId()).orElse(null);
        if (property != null) {
            Publisher pub = publisherRepository.findById(property.getPublisherId()).orElse(null);
            if (pub != null) {
                if (pub.getApiToken() == null || pub.getApiToken().isBlank()) {
                    pub.setApiToken(Publisher.generateApiToken());
                    publisherRepository.save(pub);
                }
                apiToken = pub.getApiToken();
            }
        }

        String jsSnippet = String.format(
                "<!-- Vistara Ads - %s (%dx%d) -->\n" +
                "<!-- Set data-vistara-duration=\"10\" to auto-rotate creatives every 10 seconds -->\n" +
                "<div class=\"vistara-ad\" data-vistara-placement=\"%s\" data-vistara-token=\"%s\" data-vistara-duration=\"10\" style=\"width:%dpx;height:%dpx;\"></div>\n" +
                "<script async src=\"%s/tag/vistara.js\"></script>",
                placement.getName(), placement.getWidth(), placement.getHeight(),
                placement.getId(), apiToken, placement.getWidth(), placement.getHeight(), baseUrl
        );

        String directIframe = String.format(
                "<!-- Vistara Ads Direct Iframe - %s (%dx%d) -->\n" +
                "<!-- Add &duration=10 to auto-rotate creatives every 10 seconds -->\n" +
                "<iframe src=\"%s/serve/v1/ad/frame?placementId=%s&publisherToken=%s&duration=10\" width=\"%d\" height=\"%d\" " +
                "frameborder=\"0\" scrolling=\"no\" style=\"border:none;overflow:hidden;width:%dpx;height:%dpx;\"></iframe>",
                placement.getName(), placement.getWidth(), placement.getHeight(),
                baseUrl, placement.getId(), apiToken, placement.getWidth(), placement.getHeight(),
                placement.getWidth(), placement.getHeight()
        );

        String flutterSnippet = String.format(
                "VistaraBannerAd(\n" +
                "  placementId: '%s',\n" +
                "  publisherToken: '%s',\n" +
                "  size: VistaraAdSize(width: %d, height: %d),\n" +
                "  onAdLoaded: () => print('Ad Loaded for %s'),\n" +
                ")",
                placement.getId(), apiToken, placement.getWidth(), placement.getHeight(), placement.getName()
        );

        String curlSnippet = String.format(
                "curl -X GET \"%s/serve/v1/ad?placementId=%s&width=%d&height=%d\" -H \"X-Publisher-Token: %s\"",
                baseUrl, placement.getId(), placement.getWidth(), placement.getHeight(), apiToken
        );

        return new PublisherDTOs.PlacementCodeResponse(placement.getId(), apiToken, jsSnippet, directIframe, flutterSnippet, curlSnippet);
    }

    @Transactional
    public PublisherDTOs.ApiTokenResponse getOrCreateApiToken(String publisherId) {
        Publisher publisher = publisherRepository.findById(publisherId)
                .orElseThrow(() -> new IllegalArgumentException("Publisher not found: " + publisherId));
        if (publisher.getApiToken() == null || publisher.getApiToken().isBlank()) {
            publisher.setApiToken(Publisher.generateApiToken());
            publisher = publisherRepository.save(publisher);
        }
        return new PublisherDTOs.ApiTokenResponse(
                publisher.getApiToken(),
                publisher.getId(),
                publisher.getCompanyName(),
                publisher.getCreatedAt() != null ? publisher.getCreatedAt().toString() : java.time.Instant.now().toString()
        );
    }

    @Transactional
    public PublisherDTOs.ApiTokenResponse regenerateApiToken(String publisherId) {
        Publisher publisher = publisherRepository.findById(publisherId)
                .orElseThrow(() -> new IllegalArgumentException("Publisher not found: " + publisherId));
        publisher.setApiToken(Publisher.generateApiToken());
        publisher = publisherRepository.save(publisher);
        return new PublisherDTOs.ApiTokenResponse(
                publisher.getApiToken(),
                publisher.getId(),
                publisher.getCompanyName(),
                java.time.Instant.now().toString()
        );
    }
}
