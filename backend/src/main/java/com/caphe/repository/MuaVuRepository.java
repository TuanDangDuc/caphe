package com.caphe.repository;

import com.caphe.entity.MuaVu;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface MuaVuRepository extends JpaRepository<MuaVu, UUID> {
    List<MuaVu> findByNongHoId(UUID nongHoId);
    Optional<MuaVu> findByIdAndNongHoId(UUID id, UUID nongHoId);
}
