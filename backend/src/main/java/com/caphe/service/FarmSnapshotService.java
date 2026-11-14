package com.caphe.service;

import com.caphe.entity.FarmSnapshot;
import com.caphe.repository.FarmSnapshotRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Optional;

@Service
@RequiredArgsConstructor
public class FarmSnapshotService {
    private final FarmSnapshotRepository repository;

    @Transactional(readOnly = true)
    public Optional<String> getSnapshot(String farmId) {
        return repository.findById(farmId).map(FarmSnapshot::getSnapshotData);
    }

    @Transactional
    public void saveSnapshot(String farmId, String snapshotJson) {
        FarmSnapshot entity = repository.findById(farmId)
            .orElseGet(() -> FarmSnapshot.builder().farmId(farmId).build());
        entity.setSnapshotData(snapshotJson);
        entity.setUpdatedAt(Instant.now());
        repository.save(entity);
    }
}
