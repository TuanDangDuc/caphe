package com.caphe.entity;
import java.util.UUID;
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
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(name = "BaremID")
    private UUID id;

    private BigDecimal doAmNguyen;
    private BigDecimal phanLeThapPhan;
    private BigDecimal tyLeTruPhanTram;
}
