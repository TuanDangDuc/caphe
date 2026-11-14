package com.caphe.repository;

import com.caphe.entity.NhatKyChiPhi;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface NhatKyChiPhiRepository extends JpaRepository<NhatKyChiPhi, UUID> {
    List<NhatKyChiPhi> findByMuaVuNongHoId(UUID nongHoId);
    Optional<NhatKyChiPhi> findByIdAndMuaVuNongHoId(UUID id, UUID nongHoId);
}
