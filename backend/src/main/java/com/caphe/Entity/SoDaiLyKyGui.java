package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.KhoanUngTruoc;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.entity.PhieuChotGia;
import com.caphe.entity.NongHo;
import com.fasterxml.jackson.annotation.JsonBackReference;
import com.fasterxml.jackson.annotation.JsonManagedReference;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

@Entity
@Table(name = "so_dai_ly_ky_gui")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class SoDaiLyKyGui {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "DaiLyID")
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private NongHo nongHo;

    private String tenDaiLy;
    private String soDienThoai;
    private BigDecimal tongTonKhoNguyenKg;
    private String trangThaiSo;

    @OneToMany(
            mappedBy = "daiLy",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<PhieuCanTruDotap> phieuCanTrus;

    @OneToMany(
            mappedBy = "daiLy",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<PhieuChotGia> phieuChotGias;

    @OneToMany(
            mappedBy = "daiLy",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<KhoanUngTruoc> khoanUngTruocs;
}
