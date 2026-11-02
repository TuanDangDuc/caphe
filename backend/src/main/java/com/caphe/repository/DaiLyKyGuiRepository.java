package com.caphe.repository;
import java.util.UUID;
import com.caphe.entity.SoDaiLyKyGui;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface DaiLyKyGuiRepository extends JpaRepository<SoDaiLyKyGui, UUID> {
}
