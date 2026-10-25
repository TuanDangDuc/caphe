package com.caphe.entity;

import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

@Entity
@Table(name = "BANGBAREMKETT")
@Data
@Builder
@AllArgsConstructor
@NoArgsConstructor
public class BangBaremKett {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "BaremID")
    private Long id;

    private BigDecimal doAmNguyen;
    private BigDecimal phanLeThapPhan;
    private BigDecimal tyLeTruPhanTram;
}
