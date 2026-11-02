package com.caphe.entity;
import java.util.UUID;
import com.caphe.entity.MuaVu;
import com.caphe.entity.SoDaiLyKyGui;
import com.fasterxml.jackson.annotation.JsonBackReference;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;

@Entity
@Table(name = "KHOANUNGTRUOC")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class KhoanUngTruoc {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "UngTruocID")
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JsonBackReference
    private SoDaiLyKyGui daiLy;

    private String loaiUng;
    private BigDecimal soTienGoc;
    private BigDecimal laiSuatThoaThuan;
    private LocalDate ngayUng;
    private BigDecimal duNoConLai;
    private Boolean daTatToan;
}
