package com.caphe.repository;
import java.util.UUID;
import com.caphe.entity.PhieuChotGia;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PhieuChotGiaRepository extends JpaRepository<PhieuChotGia, UUID> {
}
