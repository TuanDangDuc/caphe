package com.caphe.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.Instant;

@Entity
@Table(name = "FARM_SNAPSHOT")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class FarmSnapshot {
    @Id
    @Column(name = "farm_id", length = 100)
    private String farmId;

    @Column(name = "snapshot_data", columnDefinition = "TEXT", nullable = false)
    private String snapshotData;

    @Column(name = "updated_at")
    private Instant updatedAt;
}
