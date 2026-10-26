package com.caphe.repository;
import java.util.UUID;
import com.caphe.entity.BangBaremKett;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface BangBaremKettRepository extends JpaRepository<BangBaremKett, UUID> {
}
