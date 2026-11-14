package com.caphe.repository;

import com.caphe.entity.SoDaiLyKyGui;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface DaiLyKyGuiRepository extends JpaRepository<SoDaiLyKyGui, UUID> {
    List<SoDaiLyKyGui> findByNongHoId(UUID nongHoId);
    Optional<SoDaiLyKyGui> findByIdAndNongHoId(UUID id, UUID nongHoId);
}
