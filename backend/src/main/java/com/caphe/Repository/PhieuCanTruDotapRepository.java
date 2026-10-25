package com.caphe.repository;

import com.caphe.entity.PhieuCanTruDotap;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PhieuCanTruDotapRepository extends JpaRepository<PhieuCanTruDotap, Long> {
}
