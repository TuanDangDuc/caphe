package com.caphe.repository;

import com.caphe.entity.NongHo;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface NongHoRepository extends JpaRepository<NongHo, Long> {
}
