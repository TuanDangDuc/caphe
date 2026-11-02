package com.caphe.repository;
import java.util.UUID;
import com.caphe.entity.NhatKyChiPhi;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface NhatKyChiPhiRepository extends JpaRepository<NhatKyChiPhi, UUID> {
}
