package com.caphe.repository;

import com.caphe.entity.PhieuChotGia;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PhieuChotGiaRepository extends JpaRepository<PhieuChotGia, UUID> {
    List<PhieuChotGia> findByMuaVuNongHoId(UUID nongHoId);
    Optional<PhieuChotGia> findByIdAndMuaVuNongHoId(UUID id, UUID nongHoId);
}
