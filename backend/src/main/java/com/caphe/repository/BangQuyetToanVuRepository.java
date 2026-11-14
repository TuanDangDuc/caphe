package com.caphe.repository;

import com.caphe.entity.BangQuyetToanVu;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface BangQuyetToanVuRepository extends JpaRepository<BangQuyetToanVu, UUID> {
    List<BangQuyetToanVu> findByMuaVuNongHoId(UUID nongHoId);
    Optional<BangQuyetToanVu> findByIdAndMuaVuNongHoId(UUID id, UUID nongHoId);
}
