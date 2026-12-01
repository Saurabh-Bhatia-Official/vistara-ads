package com.vistara.ads.engine;

import com.vistara.ads.common.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
@RequestMapping("/api/v1/engines")
@Tag(name = "Core Technology Engines", description = "Endpoints for all 12 platform-wide engines status & telemetry")
public class PlatformEnginesController {

    private final PlatformEnginesService enginesService;

    public PlatformEnginesController(PlatformEnginesService enginesService) {
        this.enginesService = enginesService;
    }

    @GetMapping
    @Operation(summary = "Get operational status and telemetry for all 12 platform engines")
    public ResponseEntity<ApiResponse<List<PlatformEnginesService.EngineInfo>>> listEngines() {
        return ResponseEntity.ok(ApiResponse.ok(enginesService.getAllEngines()));
    }

    @GetMapping("/{engineId}")
    @Operation(summary = "Get detailed diagnostic telemetry for a specific engine")
    public ResponseEntity<ApiResponse<PlatformEnginesService.EngineInfo>> getEngine(@PathVariable String engineId) {
        PlatformEnginesService.EngineInfo info = enginesService.getEngineDiagnostics(engineId);
        if (info == null) {
            return ResponseEntity.status(404).body(ApiResponse.error("Engine not found: " + engineId));
        }
        return ResponseEntity.ok(ApiResponse.ok(info));
    }
}
