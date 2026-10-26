package com.caphe.repository;

import com.caphe.entity.KhoanUngTruoc;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface KhoanUngTruocRepository extends JpaRepository<KhoanUngTruoc, Long> {
}
