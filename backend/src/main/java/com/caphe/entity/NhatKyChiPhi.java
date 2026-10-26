package com.caphe.entity;

import com.caphe.entity.MuaVu;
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
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "NhatKyID")
    private Long id;

    @ManyToOne
    @JoinColumn(name = "MuaVuID", nullable = false)
    private MuaVu muaVu;

    private String giaiDoanSinhTruong;
    private String hangMucChiPhi;
    private BigDecimal soTien;
    private LocalDate ngayGhiNhan;
    private String ghiChu;
}
