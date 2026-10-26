package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.DaiLyKyGui;
import com.caphe.entity.MuaVu;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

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

    @ManyToOne
    @JoinColumn(name = "MuaVuID", nullable = false)
    private MuaVu muaVu;

    @ManyToOne
    @JoinColumn(name = "DaiLyID", nullable = false)
    private DaiLyKyGui daiLy;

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
}
