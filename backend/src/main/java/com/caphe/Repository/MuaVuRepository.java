package com.caphe.repository;
import java.util.UUID;
import com.caphe.entity.MuaVu;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface MuaVuRepository extends JpaRepository<MuaVu, UUID> {
}
