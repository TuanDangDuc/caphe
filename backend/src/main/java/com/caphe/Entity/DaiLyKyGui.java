package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.KhoanUngTruoc;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.entity.PhieuChotGia;
import com.caphe.entity.NongHo;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Entity
@Table(name = "SoDaiLyKyGui")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class DaiLyKyGui {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "DaiLyID")
    private UUID id;

    @ManyToOne
    @JoinColumn(name = "NongHoID", nullable = false)
    private NongHo nongHo;

    private String tenDaiLy;
    private String soDienThoai;
    private BigDecimal tongTonKhoNguyenKg;
    private String trangThaiSo;

    @OneToMany(mappedBy = "daiLy")
    private List<PhieuCanTruDotap> phieuCanTrus;

    @OneToMany(mappedBy = "daiLy")
    private List<PhieuChotGia> phieuChotGias;

    @OneToMany(mappedBy = "daiLy")
    private List<KhoanUngTruoc> khoanUngTruocs;
}
