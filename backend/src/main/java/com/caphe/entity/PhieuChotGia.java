package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.SoDaiLyKyGui;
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
@Table(name = "PHIEUCHOTGIA")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class PhieuChotGia {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "ChotGiaID")
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private SoDaiLyKyGui daiLy;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private MuaVu muaVu;

    private BigDecimal khoiLuongChotKg;
    private BigDecimal donGiaDaiLyChot;
    private BigDecimal tongTienBan;
    private BigDecimal tienGocCanTru;
    private BigDecimal tienLaiPhatSinh;
    private BigDecimal tienThucLinh;
    private LocalDate ngayChot;
}
