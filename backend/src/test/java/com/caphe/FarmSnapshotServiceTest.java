package com.caphe;

import com.caphe.service.FarmSnapshotService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.util.Optional;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
class FarmSnapshotServiceTest {

    @Autowired
    private FarmSnapshotService farmSnapshotService;

    @Test
    void testSaveAndGetSnapshot() {
        String farmId = "test-farm-1";
        String snapshotJson = "{\"farmer\":\"Minh\",\"seasons\":[]}";

        farmSnapshotService.saveSnapshot(farmId, snapshotJson);

        Optional<String> result = farmSnapshotService.getSnapshot(farmId);
        assertTrue(result.isPresent());
        assertEquals(snapshotJson, result.get());
    }

    @Test
    void testGetNonExistentSnapshotReturnsEmpty() {
        Optional<String> result = farmSnapshotService.getSnapshot("non-existent-farm");
        assertTrue(result.isEmpty());
    }
}
