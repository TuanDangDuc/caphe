package com.caphe.repository;

import com.caphe.entity.PhieuCanTruDotap;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PhieuCanTruDotapRepository extends JpaRepository<PhieuCanTruDotap, UUID> {
    List<PhieuCanTruDotap> findByMuaVuNongHoId(UUID nongHoId);
    Optional<PhieuCanTruDotap> findByIdAndMuaVuNongHoId(UUID id, UUID nongHoId);
}
