package com.caphe.repository;
import java.util.UUID;
import com.caphe.entity.NongHo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface NongHoRepository extends JpaRepository<NongHo, UUID> {
    Optional<NongHo> findBySoDienThoai(String soDienThoai);
    Optional<NongHo> findByEmailIgnoreCase(String email);
}
