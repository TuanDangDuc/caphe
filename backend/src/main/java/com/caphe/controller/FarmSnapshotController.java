package com.caphe.controller;

import com.caphe.exception.AuthException;
import com.caphe.service.FarmSnapshotService;
import com.caphe.util.SecurityUtils;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/nong-ho")
@RequiredArgsConstructor
public class FarmSnapshotController {
    private final FarmSnapshotService service;

    @GetMapping(value = "/{farmId}/snapshot", produces = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<String> getSnapshot(@PathVariable String farmId) {
        String ownedFarmId = resolveOwnedFarmId(farmId);
        return service.getSnapshot(ownedFarmId)
            .map(ResponseEntity::ok)
            .orElseGet(() -> ResponseEntity.noContent().build());
    }

    @PostMapping(value = "/{farmId}/snapshot", consumes = MediaType.APPLICATION_JSON_VALUE)
    public ResponseEntity<Void> uploadSnapshot(
            @PathVariable String farmId,
            @RequestBody String snapshotJson) {
        String ownedFarmId = resolveOwnedFarmId(farmId);
        service.saveSnapshot(ownedFarmId, snapshotJson);
        return ResponseEntity.ok().build();
    }

    private String resolveOwnedFarmId(String farmId) {
        UUID currentNongHoId = SecurityUtils.getCurrentNongHoId();
        if ("nong-ho-minh-hoa".equals(farmId)) {
            return currentNongHoId.toString();
        }
        try {
            UUID targetId = UUID.fromString(farmId);
            if (!targetId.equals(currentNongHoId)) {
                throw new AuthException(HttpStatus.FORBIDDEN, "Không có quyền truy cập dữ liệu nông hộ khác");
            }
            return targetId.toString();
        } catch (IllegalArgumentException notAUuid) {
            return farmId;
        }
    }
}
