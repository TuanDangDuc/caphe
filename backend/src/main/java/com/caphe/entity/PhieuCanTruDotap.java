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
@Table(name = "PHIEUCANTRUDOTAP")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class PhieuCanTruDotap {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "PhieuCanID")
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private MuaVu muaVu;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private SoDaiLyKyGui daiLy;

    private BigDecimal tongSoCanKg;
    private BigDecimal coTruBi;
    private BigDecimal soLuongBao;
    private BigDecimal trongLuongVoBao;
    private BigDecimal khoiLuongTinhKg;
    private BigDecimal doAmDoDuoc;
    private BigDecimal doTapDoDuoc;
    private BigDecimal soKyTruChuanBao;
    private BigDecimal coDuDiTruChuan;
    private BigDecimal soKyTruThucTe;
    private BigDecimal khoiLuongThucNhanKg;
    private BigDecimal donGiaGiaoDich;
    private BigDecimal thanhTien;
    private String loaiXuLy;
    private LocalDate ngayCan;
}
