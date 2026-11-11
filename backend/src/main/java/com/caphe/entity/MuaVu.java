package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.BangBaremKett;
import com.caphe.entity.SoDaiLyKyGui;
import com.caphe.entity.KhoanUngTruoc;
import com.caphe.entity.NhatKyChiPhi;
import com.caphe.entity.NongHo;
import com.caphe.entity.PhieuCanTruDotap;
import com.caphe.entity.PhieuChotGia;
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
@Table(name = "MUAVU")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class MuaVu {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "MuaVuID")
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private NongHo nongHo;

    private String tenMuaVu;
    private Integer namCanhTac;
    private BigDecimal tongCaTuoiKg;
    private BigDecimal tongCaNhanKg;
    private BigDecimal tyLeHaoHut;
    private BigDecimal giaVonHoaVon;
    private BigDecimal loiNhuanRong;
    private String trangThai;

    @OneToMany(
            mappedBy = "muaVu",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<PhieuCanTruDotap> phieuCanTrus;

    @OneToMany(
            mappedBy = "muaVu",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<PhieuChotGia> phieuChotGias;

    @OneToMany(
            mappedBy = "muaVu",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<NhatKyChiPhi> nhatKyChiPhis;

    @OneToMany(
            mappedBy = "muaVu",
            cascade = CascadeType.ALL,
            orphanRemoval = true
    )
    @JsonManagedReference
    private List<BangQuyetToanVu> bangQuyetToanVus;

}
