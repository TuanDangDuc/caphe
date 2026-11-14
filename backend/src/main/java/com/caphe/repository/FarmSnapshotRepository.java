package com.caphe.repository;

import com.caphe.entity.FarmSnapshot;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface FarmSnapshotRepository extends JpaRepository<FarmSnapshot, String> {
}
