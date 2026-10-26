package com.caphe.repository;

import com.caphe.entity.DaiLyKyGui;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface DaiLyKyGuiRepository extends JpaRepository<DaiLyKyGui, Long> {
}
