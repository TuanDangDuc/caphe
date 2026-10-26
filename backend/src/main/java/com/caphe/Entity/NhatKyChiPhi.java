package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.MuaVu;
import com.fasterxml.jackson.annotation.JsonBackReference;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "NHATKYCHIPHI")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class NhatKyChiPhi {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "NhatKyID")
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private MuaVu muaVu;

    private String giaiDoanSinhTruong;
    private String hangMucChiPhi;
    private BigDecimal soTien;
    private LocalDate ngayGhiNhan;

    @Column(columnDefinition = "TEXT")
    private String ghiChu;
}
