package com.caphe.repository;

import com.caphe.entity.KhoanUngTruoc;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface KhoanUngTruocRepository extends JpaRepository<KhoanUngTruoc, UUID> {
    List<KhoanUngTruoc> findByDaiLyNongHoId(UUID nongHoId);
    Optional<KhoanUngTruoc> findByIdAndDaiLyNongHoId(UUID id, UUID nongHoId);
    List<KhoanUngTruoc> findByDaiLyIdOrderByNgayUngAsc(UUID daiLyId);
    List<KhoanUngTruoc> findByDaiLyIdOrderByNgayUngDesc(UUID daiLyId);
}
